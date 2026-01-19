from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
import subprocess

app = Flask(__name__, static_folder="../frontend", static_url_path="")
CORS(app)

@app.route("/")
def index():
    return send_from_directory(app.static_folder, "index.html")

@app.route("/calculate", methods=["POST"])
def calculate():
    data = request.json
    num1 = data["num1"]
    op   = data["op"]
    num2 = data["num2"]
    mode = data["mode"]   # 0 int, 1 float, 2 double

    input_data = f"{mode}\n{num1}\n{op}\n{num2}\n"

    try:
        result = subprocess.run(
            ["spim", "-quiet", "-file", "../mips/calc.asm"],
            input=input_data,
            text=True,
            capture_output=True
        )
        output = result.stdout.strip().splitlines()[-1]
    except Exception as e:
        return jsonify({"error": str(e)})

    return jsonify({"result": output})

if __name__ == "__main__":
    app.run(port=5000, debug=True)
