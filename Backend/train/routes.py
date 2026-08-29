import logging
import uuid
from threading import Thread

from flask import request
from flask_restful import Resource
from flask_jwt_extended import jwt_required
from PIL import Image

from . import train_api
from .models import Cache
from .train_helper_functions import start_training
from database import DB
from utils import helper_functions as hf
from utils import file_helper_functions as fhf

logger = logging.getLogger(__name__)


@train_api.resource("/check")
class CheckData(Resource):
    @jwt_required()
    def post(self):
        try:
            images = request.files.getlist("images")
            if not images:
                raise ValueError("Upload at least one file")
            response = {}
            for image in images:
                pixels = hf.extract_face(image)
                filename = f"{uuid.uuid4()}.jpg"
                if pixels.size:
                    Image.fromarray(pixels).save(f"uploads/temp/{filename}")
                else:
                    filename = "404.jpg"
                response[image.filename] = filename
            logger.info("Face check response: %s", response)
            return (
                hf.success(
                    "data check", "data checking successful", response
                ),
                200,
            )
        except Exception as e:
            return (
                hf.failure("data check", str(e)),
                500,
            )


@train_api.resource("/start")
class StartTrain(Resource):
    @jwt_required()
    def post(self):
        try:
            cacheInstance = DB.find_one(
                Cache.collection, {"type": "cache"}
            )
            isModelTraining = False
            if cacheInstance is None:
                cacheInstance = Cache()
                cacheInstance.save()
            else:
                isModelTraining = cacheInstance["ModelTraining"][
                    "isModelTraining"
                ]
            if isModelTraining:
                raise ValueError("Model is already training.")

            Thread(target=start_training, args=()).start()

            return (
                hf.success("data training", "data training started"),
                200,
            )

        except Exception as e:
            return (
                hf.failure("model training", str(e)),
                500,
            )


@train_api.resource("/upload")
class UploadData(Resource):
    @jwt_required()
    def post(self):
        try:
            cacheInstance = DB.find_one(
                Cache.collection, {"type": "cache"}
            )
            if cacheInstance and cacheInstance["ModelTraining"]["isModelTraining"]:
                raise ValueError(
                    "Model is already training. Started at: "
                    f"{cacheInstance['ModelTraining']['lastStartedTime']}"
                )

            images = request.files.getlist("images")
            label = request.form.get("label")
            for image in images:
                fhf.save_image(image, dir="datasets", subdir=label)

            return (
                hf.success("data uploads", "data uploaded successfully"),
                200,
            )

        except Exception as e:
            return (
                hf.failure("data uploads", str(e)),
                500,
            )
