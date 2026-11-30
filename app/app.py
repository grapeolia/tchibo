from flask import Flask, jsonify, request, send_from_directory
import csv
import os

app = Flask(__name__)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
CSV_FILE = os.path.join(BASE_DIR, "students.csv")

FIELDNAMES = ["id", "first_name", "last_name", "age"]
STUDENT_FIELDS = {"first_name", "last_name", "age"}


def ensure_csv_exists():
    """Create students.csv with headers if it does not exist."""
    if not os.path.exists(CSV_FILE):
        with open(CSV_FILE, mode="w", newline="", encoding="utf-8") as file:
            writer = csv.DictWriter(file, fieldnames=FIELDNAMES)
            writer.writeheader()


def read_students():
    """Read all students from students.csv."""
    ensure_csv_exists()

    students = []

    with open(CSV_FILE, mode="r", newline="", encoding="utf-8") as file:
        reader = csv.DictReader(file)

        for row in reader:
            students.append({
                "id": int(row["id"]),
                "first_name": row["first_name"],
                "last_name": row["last_name"],
                "age": int(row["age"])
            })

    return students


def write_students(students):
    """Write all students to students.csv."""
    with open(CSV_FILE, mode="w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=FIELDNAMES)
        writer.writeheader()

        for student in students:
            writer.writerow({
                "id": student["id"],
                "first_name": student["first_name"],
                "last_name": student["last_name"],
                "age": student["age"]
            })


def get_next_id(students):
    """Generate a new ID by incrementing the highest existing ID by 1."""
    if not students:
        return 1

    return max(student["id"] for student in students) + 1


def error_response(message, status_code):
    """Return a JSON error response."""
    return jsonify({"error": message}), status_code


def get_json_body():
    """Safely read and validate request JSON body."""
    body = request.get_json(silent=True)

    if body is None or body == {}:
        return None, error_response("Request body must contain JSON fields.", 400)

    if not isinstance(body, dict):
        return None, error_response("Request body must be a JSON object.", 400)

    return body, None


def parse_age(value):
    """Validate and convert age to a non-negative integer."""
    if isinstance(value, bool):
        raise ValueError

    if isinstance(value, int):
        age = value
    elif isinstance(value, str) and value.strip().isdigit():
        age = int(value.strip())
    else:
        raise ValueError

    if age < 0:
        raise ValueError

    return age


def validate_fields(body, allowed_fields, required_fields):
    """Validate unknown and missing fields."""
    unknown_fields = set(body.keys()) - allowed_fields

    if unknown_fields:
        return f"Unknown field(s): {', '.join(sorted(unknown_fields))}."

    missing_fields = required_fields - set(body.keys())

    if missing_fields:
        return f"Missing required field(s): {', '.join(sorted(missing_fields))}."

    return None


def validate_student_data(body):
    """
    Validate full student data.

    Required fields:
    - first_name
    - last_name
    - age
    """
    field_error = validate_fields(
        body=body,
        allowed_fields=STUDENT_FIELDS,
        required_fields=STUDENT_FIELDS
    )

    if field_error:
        return None, field_error

    first_name = body["first_name"]
    last_name = body["last_name"]

    if not isinstance(first_name, str) or not first_name.strip():
        return None, "first_name must be a non-empty string."

    if not isinstance(last_name, str) or not last_name.strip():
        return None, "last_name must be a non-empty string."

    try:
        age = parse_age(body["age"])
    except ValueError:
        return None, "age must be a non-negative integer."

    return {
        "first_name": first_name.strip(),
        "last_name": last_name.strip(),
        "age": age
    }, None


def find_student_by_id(students, student_id):
    """Find one student by ID."""
    for student in students:
        if student["id"] == student_id:
            return student

    return None

@app.route("/", methods=["GET"])
def home():
    return send_from_directory(os.path.join(BASE_DIR, "html"), "index.html")

@app.route("/students", methods=["GET"])
def get_students():
    """
    Retrieve all students.

    Optional last name search:
    GET /students?last_name=Smith
    """
    students = read_students()
    last_name = request.args.get("last_name")

    if last_name is not None:
        matches = [
            student for student in students
            if student["last_name"].lower() == last_name.lower()
        ]

        if not matches:
            return error_response("Student with this last name was not found.", 404)

        return jsonify(matches), 200

    return jsonify(students), 200


@app.route("/students/<int:student_id>", methods=["GET"])
def get_student_by_id(student_id):
    """
    Retrieve a specific student by ID.

    Example:
    GET /students/1
    """
    students = read_students()
    student = find_student_by_id(students, student_id)

    if student is None:
        return error_response("Student with this ID was not found.", 404)

    return jsonify(student), 200


@app.route("/students/last-name/<string:last_name>", methods=["GET"])
def get_students_by_last_name(last_name):
    """
    Retrieve one or more students by last name.

    Example:
    GET /students/last-name/Smith
    """
    students = read_students()

    matches = [
        student for student in students
        if student["last_name"].lower() == last_name.lower()
    ]

    if not matches:
        return error_response("Student with this last name was not found.", 404)

    return jsonify(matches), 200


@app.route("/students", methods=["POST"])
def create_student():
    """
    Create a new student.

    Required JSON body:
    {
        "first_name": "John",
        "last_name": "Smith",
        "age": 20
    }
    """
    body, body_error = get_json_body()

    if body_error:
        return body_error

    validated_data, validation_error = validate_student_data(body)

    if validation_error:
        return error_response(validation_error, 400)

    students = read_students()

    new_student = {
        "id": get_next_id(students),
        "first_name": validated_data["first_name"],
        "last_name": validated_data["last_name"],
        "age": validated_data["age"]
    }

    students.append(new_student)
    write_students(students)

    return jsonify(new_student), 201


@app.route("/students/<int:student_id>", methods=["PUT"])
def update_student(student_id):
    """
    Update student information by ID.

    Required JSON body:
    {
        "first_name": "John",
        "last_name": "Brown",
        "age": 21
    }
    """
    body, body_error = get_json_body()

    if body_error:
        return body_error

    validated_data, validation_error = validate_student_data(body)

    if validation_error:
        return error_response(validation_error, 400)

    students = read_students()
    student = find_student_by_id(students, student_id)

    if student is None:
        return error_response("Student with this ID was not found.", 404)

    student["first_name"] = validated_data["first_name"]
    student["last_name"] = validated_data["last_name"]
    student["age"] = validated_data["age"]

    write_students(students)

    return jsonify(student), 200


@app.route("/students/<int:student_id>", methods=["PATCH"])
def update_student_age(student_id):
    """
    Update only student's age by ID.

    Required JSON body:
    {
        "age": 22
    }
    """
    body, body_error = get_json_body()

    if body_error:
        return body_error

    field_error = validate_fields(
        body=body,
        allowed_fields={"age"},
        required_fields={"age"}
    )

    if field_error:
        return error_response(field_error, 400)

    try:
        age = parse_age(body["age"])
    except ValueError:
        return error_response("age must be a non-negative integer.", 400)

    students = read_students()
    student = find_student_by_id(students, student_id)

    if student is None:
        return error_response("Student with this ID was not found.", 404)

    student["age"] = age
    write_students(students)

    return jsonify(student), 200


@app.route("/students/<int:student_id>", methods=["DELETE"])
def delete_student(student_id):
    """
    Delete a student by ID.

    Example:
    DELETE /students/1
    """
    students = read_students()
    student = find_student_by_id(students, student_id)

    if student is None:
        return error_response("Student with this ID was not found.", 404)

    updated_students = [
        existing_student for existing_student in students
        if existing_student["id"] != student_id
    ]

    write_students(updated_students)

    return jsonify({
        "message": "Student deleted successfully.",
        "deleted_student": student
    }), 200

@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "Student Management REST API is running.",
        "routes": {
            "get_all_students": "GET /students",
            "get_student_by_id": "GET /students/<id>",
            "get_students_by_last_name": "GET /students/last-name/<last_name>",
            "create_student": "POST /students",
            "update_student": "PUT /students/<id>",
            "update_student_age": "PATCH /students/<id>",
            "delete_student": "DELETE /students/<id>"
        }
    }), 200

if __name__ == "__main__":
    ensure_csv_exists()
    app.run(debug=True)