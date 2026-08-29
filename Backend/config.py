import os

JWT_SECRET_KEY = os.environ.get("JWT_SECRET_KEY", "super-secret-change-me")
MONGO_URI = os.environ.get("MONGO_URI", "mongodb://localhost:27017")
