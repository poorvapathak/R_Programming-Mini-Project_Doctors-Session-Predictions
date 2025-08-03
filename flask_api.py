
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

@app.route('/predict', methods=['POST'])
def predict():
    data = request.get_json()
    usage_time = float(data.get('usage_time', 0))
    login_hour = int(data.get('login_hour', 0))
    logout_hour = int(data.get('logout_hour', 0))

    # ✅ Dummy prediction logic
    if usage_time > 2.0 and 9 <= login_hour <= 17:
        prediction = "Likely to Attend"
    else:
        prediction = "Unlikely to Attend"

    return jsonify({'prediction': prediction})

if __name__ == '__main__':
    app.run(debug=True, port=5000)  # Explicitly set port to 5000