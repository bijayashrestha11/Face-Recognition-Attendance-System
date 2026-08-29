import logging

import nepali_datetime
from database import DB

logger = logging.getLogger(__name__)


class Classes:
    """Attendance model for classes.

    Document structure in MongoDB:
        {
            class_name: str,
            attendance: {
                subject_name: {
                    date: [list_of_attendees]
                }
            }
        }
    """

    collection = "classes"

    def __init__(self, class_name, subject_name=None, attendees=None):
        self.class_name = class_name
        if subject_name is not None:
            self.subject_name = subject_name
            self.attendees = attendees or []
            self.date = nepali_datetime.date.today().strftime("%K-%n-%D")

    def json(self):
        attendance = {
            self.subject_name: {
                self.date: self.attendees,
            }
        }
        return {
            "class_name": self.class_name,
            "attendance": attendance,
        }

    def save(self):
        logger.info("Saving new class: %s", self.class_name)
        return DB.insert_one(self.collection, data=self.json())

    def check_class(self):
        classes = DB.find_one(
            self.collection, query={"class_name": self.class_name}
        )
        return classes is not None

    def check_subject(self):
        subject = DB.find_one(
            self.collection,
            query={
                "class_name": self.class_name,
                f"attendance.{self.subject_name}": {"$exists": True},
            },
        )
        return subject is not None

    def add_subject(self):
        logger.info("Adding subject: %s", self.subject_name)
        new_subject = {
            self.date: self.attendees,
        }
        return DB.find_one_and_update(
            self.collection,
            query={"class_name": self.class_name},
            data={f"attendance.{self.subject_name}": new_subject},
            action="$set",
        )

    def add_date(self):
        logger.info("Adding date: %s", self.date)
        new_date = self.attendees
        return DB.find_one_and_update(
            self.collection,
            query={"class_name": self.class_name},
            data={f"attendance.{self.subject_name}.{self.date}": new_date},
            action="$set",
        )

    def find_attendance(self):
        attendance = DB.find_one(
            self.collection, query={"class_name": self.class_name}
        )
        return attendance
