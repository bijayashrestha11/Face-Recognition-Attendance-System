import logging
from datetime import datetime

from database import DB
from .models import Cache

logger = logging.getLogger(__name__)


def start_training():
    """Run the model training pipeline with cache status tracking."""
    # Imported here because it pulls in TensorFlow/Keras.
    from utils.add_new_datasets import updated_train

    try:
        DB.update_one(
            Cache.collection,
            {"type": "cache"},
            {
                "ModelTraining.isModelTraining": True,
                "ModelTraining.lastStartedTime": datetime.now(),
                "ModelTraining.lastEndedTime": None,
            },
        )
        updated_train()
        DB.update_one(
            Cache.collection,
            {"type": "cache"},
            {
                "ModelTraining.isModelTraining": False,
                "ModelTraining.lastEndedTime": datetime.now(),
            },
        )
        logger.info("Training completed successfully")
    except Exception as e:
        DB.update_one(
            Cache.collection,
            {"type": "cache"},
            {
                "ModelTraining.isModelTraining": False,
                "ModelTraining.lastEndedTime": datetime.now(),
            },
        )
        logger.error("Training failed: %s", e)
