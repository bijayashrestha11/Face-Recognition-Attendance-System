from database import DB


class Cache:
    """Cache model for tracking model training status.

    Document structure in MongoDB:
        {
            type: "cache",
            ModelTraining: {
                isModelTraining: bool,
                lastStartedTime: datetime or None,
                lastEndedTime: datetime or None,
            }
        }
    """

    collection = "cache"

    def __init__(self):
        pass

    def save(self):
        return DB.insert_one(self.collection, data=self.json())

    def json(self):
        return {
            "type": "cache",
            "ModelTraining": {
                "isModelTraining": False,
                "lastStartedTime": None,
                "lastEndedTime": None,
            },
        }
