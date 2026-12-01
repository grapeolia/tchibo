from flask import Flask, render_template
import os

app = Flask(__name__, template_folder="html")



@app.route("/", methods=["GET"])
def home():
    return render_template("index.html", pod_ip=os.getenv("POD_IP", "Unavailable"))