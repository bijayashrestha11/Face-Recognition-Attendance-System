import logging

from flask import request
from flask_restful import Resource
from flask_jwt_extended import (
    create_access_token,
    create_refresh_token,
    jwt_required,
    get_jwt_identity,
    get_jwt,
)
from json import loads
from bson.json_util import dumps

from extensions import bcrypt, BLOCKLIST
from database import DB
from auth.models import User, Teacher
from . import user_api
from . import auth_helper_functions as ahf
from utils import helper_functions as hf
from utils import file_helper_functions as fhf

logger = logging.getLogger(__name__)


@user_api.resource("/register")
class RegisterUsers(Resource):
    def post(self):
        try:
            subjects = loads(request.form.get("subjects"))

            inputData = {
                "username": request.form.get("username").lower(),
                "email": request.form.get("email"),
                "password": request.form.get("password"),
                "fullname": request.form.get("fullname"),
                "subjects": subjects,
            }
            pw_hash = bcrypt.generate_password_hash(
                request.form.get("password"), 10
            )

            ahf.check_email(inputData["email"])
            inputData["username"] = ahf.check_username(inputData["username"])
            ahf.check_password(inputData["password"])

            if DB.find_one(
                User.collection, {"username": inputData["username"]}
            ) is not None:
                raise ValueError(
                    f"User with username {inputData['username']} already exists."
                )
            if DB.find_one(
                User.collection, {"email": inputData["email"]}
            ) is not None:
                raise ValueError(
                    "Email already in use. "
                    "Please try 'Forgot Password' to retrieve your account."
                )

            file = request.files.get("image")
            filename = None
            if file:
                filename = fhf.save_image(file)

            user = User(
                username=inputData["username"],
                email=inputData["email"],
                password=pw_hash,
                image=filename,
            )

            teacher = Teacher(
                user_id=inputData["username"],
                name=inputData["fullname"],
                subjects=inputData["subjects"],
            )
            user.save()
            teacher.save()

            token = {
                "access_token": create_access_token(
                    identity=inputData["username"], fresh=True
                ),
                "refresh_token": create_refresh_token(
                    identity=inputData["username"]
                ),
            }

            return (
                hf.success(
                    "user registration", "user registered successfully", token
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("user registration", str(e)),
                500,
            )

    @jwt_required()
    def get(self):
        try:
            users = DB.find_many(User.collection, {}, ["username", "email"])

            return (
                hf.success(
                    "registered users",
                    "registered users fetched successfully",
                    loads(dumps(users)),
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("Fetching registered users", str(e)),
                500,
            )


@user_api.resource("/login")
class LoginUser(Resource):
    def post(self):
        try:
            inputData = request.get_json()
            user = DB.find_one(
                User.collection, {"username": inputData["username"].lower()}
            )

            if not user:
                raise ValueError("User doesn't exist")

            pw_compare = bcrypt.check_password_hash(
                user["password"], inputData["password"]
            )
            if not pw_compare:
                raise ValueError("Invalid credentials")

            token = {
                "access_token": create_access_token(
                    identity=user["username"], fresh=True
                ),
                "refresh_token": create_refresh_token(
                    identity=user["username"]
                ),
            }

            return (
                hf.success("user login", "user logged in successfully", token),
                200,
            )

        except Exception as e:
            return (
                hf.failure("user login", str(e)),
                401,
            )


@user_api.resource("/refresh")
class TokenRefresh(Resource):
    @jwt_required(refresh=True)
    def post(self):
        try:
            current_user = get_jwt_identity()
            new_token = create_access_token(
                identity=current_user, fresh=False
            )
            token = {
                "access_token": new_token,
            }

            return (
                hf.success(
                    "token refresh", "token refreshed successfully", token
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("token refresh", str(e)),
                401,
            )


@user_api.resource("/logout")
class Logout(Resource):
    @jwt_required()
    def post(self):
        try:
            jti = get_jwt()["jti"]
            BLOCKLIST.add(jti)

            return (
                hf.success(
                    "User logout", "user logged out successfully"
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("user logout", str(e)),
                401,
            )
