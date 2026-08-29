import logging
import pickle

from .constants import (
    path_to_facenet_model,
    path_to_saved_model,
    path_to_face_embeddings,
)
from .helper_functions import get_faces, get_embedding
from .videoStream import WebcamVideoStream

logger = logging.getLogger(__name__)


def load_models():
    """Load the FaceNet model, SVM classifier, and label encoder."""
    from keras.models import load_model
    from numpy import load
    from sklearn.preprocessing import LabelEncoder

    fn_model = load_model(path_to_facenet_model)
    logger.info("Facenet model loaded")
    data = load(path_to_face_embeddings)
    trainX, trainy, testX, testy = (
        data["arr_0"],
        data["arr_1"],
        data["arr_2"],
        data["arr_3"],
    )
    out_encoder = LabelEncoder()
    out_encoder.fit(trainy)
    trainy = out_encoder.transform(trainy)
    testy = out_encoder.transform(testy)
    model = pickle.load(open(path_to_saved_model, "rb"))
    logger.info("SVC model loaded")
    return fn_model, model, out_encoder


def predict(time):
    """Run face recognition on webcam stream for a given time.

    Args:
        time: Duration in minutes to run recognition.

    Returns:
        set: Set of recognized names.
    """
    fn_model, model, out_encoder = load_models()
    vid = WebcamVideoStream(0, time=float(time)).start()
    names = set()
    while not vid.stopped:
        frame = vid.read()
        faces, frame = get_faces(frame, isFrame=True)

        if not len(faces):
            continue

        face_embeddeds = [get_embedding(fn_model, face) for face in faces]
        yhat_classes = model.predict(face_embeddeds)
        yhat_prob = model.predict_proba(face_embeddeds)

        predict_names = out_encoder.inverse_transform(yhat_classes)
        for i, yhat_class in enumerate(yhat_classes):
            class_index = yhat_class
            class_probability = yhat_prob[i, class_index] * 100
            logger.info(
                "Predicted: %s (%.3f)", predict_names[i], class_probability
            )
            if class_probability > 95.0:
                names.add(predict_names[i])
    return names
