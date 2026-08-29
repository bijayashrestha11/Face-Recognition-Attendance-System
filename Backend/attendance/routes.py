import logging
from threading import Thread

from flask import request, Response
from flask_restful import Resource
from flask_jwt_extended import jwt_required, get_jwt_identity
from json import loads
from bson.json_util import dumps

from . import attendance_api
from . import attendance_helper_functions as ahf
from attendance.models import Classes
from auth.models import Teacher
from database import DB
from utils import helper_functions as hf
from utils import webcam
from utils import videoStream

logger = logging.getLogger(__name__)


@attendance_api.resource("/userinfo")
class UserInfo(Resource):
    @jwt_required()
    def get(self):
        try:
            username = get_jwt_identity()
            user = DB.find_one(Teacher.collection, {"user_id": username})
            if not user:
                raise ValueError("User doesn't exist")

            return (
                hf.success(
                    "user info",
                    "user info fetched successfully",
                    loads(dumps(user)),
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("user Info", str(e)),
                500,
            )


@attendance_api.resource("/takeattendance")
class TakeAttendance(Resource):
    @jwt_required()
    def post(self):
        try:
            inputData = request.get_json()
            subject_name = inputData["subjectname"]
            class_name = inputData["classname"]
            attendance_time = inputData["time"]

            def long_recognition(time):
                names = webcam.predict(time)
                names = list(names)
                class_attendance = Classes(class_name, subject_name, names)
                if class_attendance.check_subject():
                    class_attendance.add_date()
                elif class_attendance.check_class():
                    class_attendance.add_subject()
                else:
                    class_attendance.save()
                logger.info("Recognized names: %s", names)

            thread = Thread(
                target=long_recognition, kwargs={"time": attendance_time}
            )
            thread.start()

            return (
                hf.success(
                    "take attendance",
                    f"attendance started for {attendance_time} minutes",
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("take attendance", str(e)),
                500,
            )


@attendance_api.resource("/getattendancelist")
class GetAttendanceList(Resource):
    @jwt_required()
    def get(self):
        try:
            inputData = request.args
            class_name = inputData.get("classname")
            subject_name = inputData.get("subjectname")
            class_obj = Classes(class_name)
            class_attendance = class_obj.find_attendance()
            if not class_attendance:
                raise ValueError(f"Class '{class_name}' not found")
            if subject_name not in class_attendance.get("attendance", {}):
                raise ValueError(
                    f"Subject '{subject_name}' not found for class '{class_name}'"
                )
            attendance_list = class_attendance["attendance"][subject_name]
            return (
                hf.success(
                    "get attendance list",
                    f"attendance list for {class_name}, ({subject_name}).",
                    attendance_list,
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("get attendance list", str(e)),
                500,
            )


@attendance_api.resource("/getattendance")
class GetAttendance(Resource):
    @jwt_required()
    def get(self):
        try:
            inputData = request.args
            subject_name = inputData.get("subjectname")
            class_name = inputData.get("classname")
            date = inputData.get("date")

            class_obj = Classes(class_name)
            classattendance = class_obj.find_attendance()
            if not classattendance:
                raise ValueError(f"Class '{class_name}' not found")
            attendance_data = classattendance.get("attendance", {})
            if subject_name not in attendance_data:
                raise ValueError(
                    f"Subject '{subject_name}' not found for class '{class_name}'"
                )
            if date not in attendance_data[subject_name]:
                raise ValueError(f"No attendance data for date '{date}'")
            attendance = attendance_data[subject_name][date]

            return (
                hf.success(
                    "get attendance",
                    f"attendance for {date}.",
                    attendance,
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("get attendance", str(e)),
                401,
            )


@attendance_api.resource("/getinfo")
class GetStudentInfo(Resource):
    @jwt_required()
    def get(self):
        try:
            dataIn = request.args
            class_name = dataIn.get("classname")
            subject_name = dataIn.get("subjectname")
            class_obj = Classes(class_name)
            classattendance = class_obj.find_attendance()
            if not classattendance:
                raise ValueError(f"Class '{class_name}' not found")
            attendance_data = classattendance.get("attendance", {})
            if subject_name not in attendance_data:
                raise ValueError(
                    f"Subject '{subject_name}' not found for class '{class_name}'"
                )
            attendance = attendance_data[subject_name]
            total_days = len(attendance)
            working_days = ahf.countDays(attendance)
            return_item = {
                "total_days": total_days,
                "working_days": working_days,
            }

            return (
                hf.success(
                    "get student info",
                    "successfully loaded.",
                    return_item,
                ),
                200,
            )

        except Exception as e:
            return (
                hf.failure("get student info", str(e)),
                401,
            )


@attendance_api.resource("/getstream/<float:time>")
class Stream(Resource):
    @jwt_required()
    def get(self, time):
        try:
            src = 0
            vid = videoStream.WebcamVideoStream(src, time)
            return Response(
                vid.update(),
                mimetype="multipart/x-mixed-replace; boundary=frame",
            )
        except Exception as e:
            return (
                hf.failure("get stream", str(e)),
                500,
            )
