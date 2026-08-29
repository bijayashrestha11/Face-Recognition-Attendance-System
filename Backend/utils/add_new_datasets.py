import logging
import pickle

from numpy import asarray, load, concatenate, savez_compressed, where, delete
from os import listdir
from os.path import isdir
from keras.models import load_model
from sklearn.svm import SVC
from sklearn.preprocessing import LabelEncoder, Normalizer

from .helper_functions import get_embedding, extract_face

logger = logging.getLogger(__name__)


def train_model(trainX, trainy):
    """Train an SVM model on the face embeddings and save it."""
    in_encoder = Normalizer(norm="l2")
    trainX = in_encoder.transform(trainX)
    out_encoder = LabelEncoder()
    out_encoder.fit(trainy)
    trainy = out_encoder.transform(trainy)

    model = SVC(kernel="linear", probability=True)
    model.fit(trainX, trainy)
    filename = "model.sav"
    pickle.dump(model, open(filename, "wb"))
    logger.info("Model updated successfully")


def load_faces(directory):
    """Load images and extract faces for all images in a directory."""
    faces = list()
    for filename in listdir(directory):
        path = directory + filename
        face = extract_face(path)
        if not face.size:
            raise ValueError(f"Failed to extract face from {path}")
        faces.append(face)
    return faces


def load_new_dataset(directory, trained_classes):
    """Load a dataset that contains one subdir for each class."""
    X, y = list(), list()
    for subdir in listdir(directory):
        if subdir in trained_classes:
            continue
        path = directory + subdir + "/"
        if not isdir(path):
            continue
        faces = load_faces(path)
        labels = [subdir for _ in range(len(faces))]
        logger.info(">loaded %d examples for class: %s", len(faces), subdir)
        X.extend(faces)
        y.extend(labels)
    return asarray(X), asarray(y)


def get_deleted_classes(directory, trained_classes):
    """Find classes that were removed from the dataset directory."""
    current_dirs = set()
    for subdir in listdir(directory):
        path = directory + subdir + "/"
        if not isdir(path):
            continue
        current_dirs.add(subdir)

    deleted_classes = trained_classes - current_dirs
    return deleted_classes


def get_new_embeddings(trainX):
    """Convert each face in the train set to an embedding."""
    model = load_model("facenet_keras.h5")
    logger.info("FaceNet model loaded for embeddings")
    newTrainX = list()
    for face_pixels in trainX:
        embedding = get_embedding(model, face_pixels)
        newTrainX.append(embedding)
    newTrainX = asarray(newTrainX)
    logger.info("New embeddings shape: %s", newTrainX.shape)
    return newTrainX


def updated_train():
    """Main training pipeline: load data, compute embeddings, train model."""
    datasets_dir = "uploads/datasets/"

    data = load("datasets-embeddings.npz")
    trainX, trainy = data["arr_0"], data["arr_1"]
    logger.info("Dataset: train=%s", trainX.shape)

    trained_classes = set(trainy)

    new_trainX, new_trainy = load_new_dataset(datasets_dir, trained_classes)
    logger.info(
        "New data: %s, %s", new_trainX.shape, new_trainy.shape
    )

    new_trainX = get_new_embeddings(new_trainX)
    logger.info(
        "New embeddings: %s, type=%s", new_trainX.shape, type(new_trainX)
    )

    updated_trainX = trainX
    updated_trainy = trainy
    if new_trainX.size:
        updated_trainX = concatenate((trainX, new_trainX))
        updated_trainy = concatenate((trainy, new_trainy))
    logger.info(
        "Updated data: %s, %s", updated_trainX.shape, updated_trainy.shape
    )

    deleted_classes = get_deleted_classes(datasets_dir, trained_classes)
    for del_class in deleted_classes:
        indices_train = where(updated_trainy == del_class)[0]
        updated_trainX = delete(updated_trainX, indices_train, axis=0)
        updated_trainy = delete(updated_trainy, indices_train, axis=0)

    if new_trainX.size or deleted_classes:
        savez_compressed(
            "datasets-embeddings.npz", updated_trainX, updated_trainy
        )
        train_model(updated_trainX, updated_trainy)


if __name__ == "__main__":
    updated_train()
