from datetime import datetime
from flask_sqlalchemy import SQLAlchemy
from werkzeug.security import generate_password_hash, check_password_hash
from application.config import db

class User(db.Model):
    __tablename__ = "users"

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(100), unique=True, nullable=False)
    password_hash = db.Column(db.String(256), nullable=False)
    
    # Personal info
    dob = db.Column(db.Date)  # date of birth
    sex = db.Column(db.String(10))  # male/female/other
    height = db.Column(db.Float)  # in cm
    weight = db.Column(db.Float)  # in kg
    target_weight = db.Column(db.Float)  # optional target weight
    activity_level = db.Column(db.String(50))  # e.g., sedentary, moderate, active
    medical_conditions = db.Column(db.String(200))  # comma separated
    allergies = db.Column(db.String(200))  # comma separated
    diet_type = db.Column(db.String(50))  # e.g., vegan, keto, balanced
    goal = db.Column(db.String(50))  # e.g., weight_loss, muscle_gain

    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    def set_password(self, password):
        self.password_hash = generate_password_hash(password)

    def check_password(self, password):
        return check_password_hash(self.password_hash, password)

    def __repr__(self):
        return f"<User {self.email}>"
