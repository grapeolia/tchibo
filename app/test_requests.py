import requests
import json
import os

BASE_URL = "http://127.0.0.1:8000"

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
RESULTS_FILE = os.path.join(BASE_DIR, "results.txt")


def format_response(response):
    """Format HTTP response for console and results.txt output."""
    try:
        response_body = response.json()
        formatted_body = json.dumps(response_body, indent=4)
    except ValueError:
        formatted_body = response.text

    return (
        f"Status Code: {response.status_code}\n"
        f"Response:\n{formatted_body}\n"
    )


def log_result(title, response):
    """Print result to console and write it to results.txt."""
    result = (
        f"\n{'=' * 70}\n"
        f"{title}\n"
        f"{'=' * 70}\n"
        f"{format_response(response)}"
    )

    print(result)

    with open(RESULTS_FILE, mode="a", encoding="utf-8") as file:
        file.write(result)


def get_all_students():
    response = requests.get(f"{BASE_URL}/students")
    log_result("GET: Retrieve all existing students", response)
    return response


def create_student(first_name, last_name, age):
    student_data = {
        "first_name": first_name,
        "last_name": last_name,
        "age": age
    }

    response = requests.post(f"{BASE_URL}/students", json=student_data)
    log_result(f"POST: Create student {first_name} {last_name}", response)
    return response


def get_student_by_id(student_id):
    response = requests.get(f"{BASE_URL}/students/{student_id}")
    log_result(f"GET: Retrieve student with ID {student_id}", response)
    return response


def patch_student_age(student_id, age):
    update_data = {
        "age": age
    }

    response = requests.patch(f"{BASE_URL}/students/{student_id}", json=update_data)
    log_result(f"PATCH: Update age of student with ID {student_id}", response)
    return response


def put_student(student_id, first_name, last_name, age):
    update_data = {
        "first_name": first_name,
        "last_name": last_name,
        "age": age
    }

    response = requests.put(f"{BASE_URL}/students/{student_id}", json=update_data)
    log_result(f"PUT: Update student with ID {student_id}", response)
    return response


def delete_student(student_id):
    response = requests.delete(f"{BASE_URL}/students/{student_id}")
    log_result(f"DELETE: Delete student with ID {student_id}", response)
    return response


def get_created_student_id(response):
    """Extract created student ID from POST response."""
    try:
        response_data = response.json()
        return response_data["id"]
    except (ValueError, KeyError):
        return None


def main():
    # Clear previous results.txt content before starting a new test run
    with open(RESULTS_FILE, mode="w", encoding="utf-8") as file:
        file.write("REST API Test Results\n")

    # 1. Retrieve all existing students GET
    get_all_students()

    # 2. Create three students POST
    first_student_response = create_student("John", "Smith", 20)
    second_student_response = create_student("Anna", "Brown", 21)
    third_student_response = create_student("Michael", "Johnson", 22)

    first_student_id = get_created_student_id(first_student_response)
    second_student_id = get_created_student_id(second_student_response)
    third_student_id = get_created_student_id(third_student_response)

    if None in [first_student_id, second_student_id, third_student_id]:
        print("Error: Could not retrieve IDs of created students.")
        return

    # 3. Retrieve information about all existing students GET
    get_all_students()

    # 4. Update the age of the second student PATCH
    patch_student_age(second_student_id, 25)

    # 5. Retrieve information about the second student GET
    get_student_by_id(second_student_id)

    # 6. Update the first name, last name and age of the third student PUT
    put_student(third_student_id, "David", "Wilson", 30)

    # 7. Retrieve information about the third student GET
    get_student_by_id(third_student_id)

    # 8. Retrieve all existing students GET
    get_all_students()

    # 9. Delete the first user DELETE
    delete_student(first_student_id)

    # 10. Retrieve all existing students GET
    get_all_students()

    print(f"\nResults were written to: {RESULTS_FILE}")


if __name__ == "__main__":
    main()