from typing import Optional
from database import DB


class User:
    """User model for authentication.

    Fields:
        username: str
        email: str
        password: str (bcrypt hash)
        image: Optional[str] (profile image filename)
    """

    collection = "users"

    def __init__(
        self,
        username: str,
        email: str,
        password: str,
        image: Optional[str] = None,
    ):
        self.username = username
        self.email = email
        self.password = password
        self.image = image

    def save(self):
        return DB.insert_one(self.collection, data=self.json())

    def json(self):
        return {
            "username": self.username,
            "email": self.email,
            "password": self.password,
            "image": self.image,
        }


class Teacher:
    """Teacher model linked to a User.

    Fields:
        user_id: str (username of the linked user)
        name: str (full name)
        subjects: dict (subject name -> list of class names)
    """

    collection = "teacher"

    def __init__(
        self,
        user_id: str,
        name: str,
        subjects: dict,
    ):
        self.user_id = user_id
        self.name = name
        self.subjects = subjects

    def json(self):
        return {
            "user_id": self.user_id,
            "name": self.name,
            "subjects": self.subjects,
        }

    def save(self):
        return DB.insert_one(self.collection, data=self.json())
