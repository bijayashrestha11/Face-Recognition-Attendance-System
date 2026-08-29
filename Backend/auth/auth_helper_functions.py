import re


def check_email(email: str):
    if not re.match(r"[^@]+@[^@]+\.[^@]+", email):
        raise ValueError("Please enter a valid email.")


def check_username(username: str):
    if not (6 <= len(username) <= 20):
        raise ValueError(
            "Username length should be greater than 6 and less than 20."
        )
    if not re.match(
        r"^(?=[a-zA-Z0-9._]{6,20}$)(?!.*[_.]{2})[^_.].*[^_.]$", username
    ):
        raise ValueError(
            "Please use only alphanumeric characters in username "
            "(a-z, A-Z, 0-9, . and _)."
        )
    return username.lower()


def check_password(password: str):
    if len(password) < 8:
        raise ValueError("Password must be at least 8 characters long.")
