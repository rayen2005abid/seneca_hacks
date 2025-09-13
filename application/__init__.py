from flask import Flask, request
from flask_cors import CORS
from application.config import Config, db
from application.routes.auth import auth_bp
from application.routes.profile import update_profile_bp

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    db.init_app(app)
    CORS(app)

    # Import and register blueprints
    from application.routes.auth import auth_bp
    app.register_blueprint(auth_bp)
    app.register_blueprint(update_profile_bp)

    with app.app_context():
        db.create_all()  # Create tables

    return app
