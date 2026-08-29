import logging
import os

from flask import Flask, send_from_directory
from flask_cors import CORS
from config import JWT_SECRET_KEY
from extensions import bcrypt, jwt, BLOCKLIST

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)

UPLOAD_FOLDER = "uploads"
os.makedirs(os.path.join(UPLOAD_FOLDER, "temp"), exist_ok=True)
os.makedirs(os.path.join(UPLOAD_FOLDER, "datasets"), exist_ok=True)

app = Flask(__name__)
app.config["UPLOAD_FOLDER"] = UPLOAD_FOLDER
app.config["JWT_SECRET_KEY"] = JWT_SECRET_KEY
# Let flask-jwt-extended errors (e.g. missing/expired token) reach the
# client as proper 401 responses instead of flask-restful's generic 500.
app.config["PROPAGATE_EXCEPTIONS"] = True

bcrypt.init_app(app)
jwt.init_app(app)
CORS(app)

from auth import user_bp
from attendance import attendance_bp
from train import train_bp

app.register_blueprint(user_bp)
app.register_blueprint(attendance_bp)
app.register_blueprint(train_bp)


@app.route("/")
def index():
    return "Hello World!"


@app.route("/face/<string:imagename>", methods=["GET", "POST"])
def download_and_remove_detected_face(imagename):
    return send_from_directory(app.config["UPLOAD_FOLDER"], "temp/" + imagename)


@jwt.token_in_blocklist_loader
def check_if_token_in_blocklist(_, decrypted_token):
    return decrypted_token["jti"] in BLOCKLIST


if __name__ == "__main__":
    app.run()
