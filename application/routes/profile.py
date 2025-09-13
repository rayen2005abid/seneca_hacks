from flask import Blueprint, request, jsonify
from application.models.users import User
from application.config import db

update_profile_bp = Blueprint("profile", __name__)

@update_profile_bp.route("/update-profile", methods=["POST"])
def update_profile():
    data = request.get_json()
    user_id = data.get("user_id")
    user = User.query.get(user_id)

    if not user:
        return jsonify({"status": "error", "message": "User not found"}), 404

    # Update user attributes
    user.dob = data.get("dob", user.dob)
    user.sex = data.get("sex", user.sex)  # <-- corrected
    user.height = data.get("height", user.height)
    user.weight = data.get("weight", user.weight)
    user.target_weight = data.get("target_weight", user.target_weight)
    user.activity_level = data.get("activity_level", user.activity_level)
    user.medical_conditions = data.get("medical_conditions", user.medical_conditions)
    user.allergies = data.get("allergies", user.allergies)
    user.diet_type = data.get("diet_type", user.diet_type)
    user.goal = data.get("goal", user.goal)

    db.session.commit()

    return jsonify({"status": "success", "message": "Profile updated successfully"}), 200

