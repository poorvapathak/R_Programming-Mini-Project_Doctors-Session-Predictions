# app.py
import streamlit as st
import requests

st.title("Doctor Survey Attendance Predictor")

# Input fields for user
usage_time = st.number_input("Enter Usage Time", min_value=0.0)
login_hour = st.number_input("Enter Login Hour (0-23)", min_value=0, max_value=23)
logout_hour = st.number_input("Enter Logout Hour (0-23)", min_value=0, max_value=23)

# Submit button
if st.button("Predict Attendance"):
    # Send data to Flask API
    input_data = {
        "usage_time": usage_time,
        "login_hour": login_hour,
        "logout_hour": logout_hour
    }

    try:
        response = requests.post("http://127.0.0.1:5000/predict", json=input_data)

        if response.status_code == 200:
            prediction = response.json().get("prediction")
            st.success(f"Prediction: {'Likely to Attend' if prediction == 1 else 'Unlikely to Attend'}")
        else:
            st.error(f"API Error: {response.status_code}")
    except Exception as e:
        st.error(f"Error connecting to API: {e}")
