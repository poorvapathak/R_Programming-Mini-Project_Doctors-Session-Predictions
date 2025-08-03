import streamlit as st
import requests

st.set_page_config(page_title="Doctor Survey Attendance Predictor", layout="centered")
st.title("🩺 Doctor Survey Attendance Predictor")

# Input fields
usage_time = st.number_input("Enter Usage Time", min_value=0.0, format="%.2f")
login_hour = st.number_input("Enter Login Hour (0-23)", min_value=0, max_value=23)
logout_hour = st.number_input("Enter Logout Hour (0-23)", min_value=0, max_value=23)

# Predict button
if st.button("Predict Attendance"):
    payload = {
        "usage_time": usage_time,
        "login_hour": login_hour,
        "logout_hour": logout_hour
    }

    try:
        # Corrected port to match the Flask API
        response = requests.post("http://127.0.0.1:5000/predict", json=payload)

        if response.status_code == 200:
            prediction = response.json().get("prediction", "")
            st.success(f"✅ Prediction: {prediction}")
        else:
            st.error("❌ Error: " + response.json().get("error", "Unknown error"))
    except requests.exceptions.RequestException as e:
        st.error(f"❌ Could not connect to API: {e}")