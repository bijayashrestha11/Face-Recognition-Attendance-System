# Face detection with MTCNN
from PIL import Image
from numpy import asarray
from numpy import expand_dims
from typing import Any, Mapping, Optional, Union

# NOTE: mtcnn (pulls in TensorFlow) and cv2 are imported lazily inside the
# face functions so the API can boot and serve non-ML routes without the
# heavy ML dependencies installed.


def extract_face(filename, required_size=(160, 160)):
    """Extract a single face from a given photograph."""
    from mtcnn.mtcnn import MTCNN

    image = Image.open(filename)
    image = image.convert("RGB")
    pixels = asarray(image)
    detector = MTCNN()
    results = detector.detect_faces(pixels)

    if not results:
        return asarray(list())
    x1, y1, width, height = results[0]["box"]
    x1, y1 = abs(x1), abs(y1)
    x2, y2 = x1 + width, y1 + height
    face = pixels[y1:y2, x1:x2]
    image = Image.fromarray(face)
    image = image.resize(required_size)
    face_array = asarray(image)
    return face_array


def get_faces(file, isFrame=False, required_size=(160, 160)):
    """Extract all faces from a given photograph or frame.

    Args:
        file: path to file or frame image array
        isFrame: True if file is a numpy array frame
        required_size: output face size tuple
    """
    import cv2
    from mtcnn.mtcnn import MTCNN

    if isFrame:
        image = Image.fromarray(file)
    else:
        image = Image.open(file)

    image = image.convert("RGB")
    pixels = asarray(image)
    detector = MTCNN()
    results = detector.detect_faces(pixels)
    faces = list()
    for i in range(len(results)):
        x1, y1, width, height = results[i]["box"]
        x1, y1 = abs(x1), abs(y1)
        x2, y2 = x1 + width, y1 + height
        face = pixels[y1:y2, x1:x2]
        cv2.rectangle(
            pixels, pt1=(x1, y1), pt2=(x2, y2), color=(255, 0, 0), thickness=2
        )
        image = Image.fromarray(face)
        image = image.resize(required_size)
        face_array = asarray(image)
        faces.append(face_array)
    return faces, pixels


def get_embedding(model, face_pixels):
    """Get the face embedding for one face."""
    face_pixels = face_pixels.astype("float32")
    mean, std = face_pixels.mean(), face_pixels.std()
    face_pixels = (face_pixels - mean) / std
    samples = expand_dims(face_pixels, axis=0)
    yhat = model.predict(samples)
    return yhat[0]


JSONType = Mapping[str, Any]


def success(operation: str, msg: str, data: Optional[JSONType] = None) -> JSONType:
    """Return a formatted dictionary for successful cases."""
    return {
        "operation": operation,
        "success": True,
        "message": msg,
        "data": data,
    }


def failure(operation: str, msg: str) -> Mapping[str, Union[str, bool]]:
    """Return a formatted dictionary for failure cases or exceptions."""
    return {
        "operation": operation,
        "success": False,
        "message": msg,
    }


image_extensions = {"png", "jpg", "jpeg", "gif", "bmp", "svg"}


def is_image(filename: str) -> str:
    """Check if the filename is a valid image.

    Returns:
        str: Extension of the filename if valid.

    Raises:
        ValueError: If the extension is not a valid image type.
    """
    extension = filename.rsplit(".", 1)[-1].lower()
    if extension not in image_extensions:
        raise ValueError(
            f"Invalid image: {filename}. Allowed extensions: {image_extensions}"
        )
    return extension


pdf_extensions = {"pdf"}


def is_pdf(filename: str) -> str:
    """Check if the filename is a valid PDF.

    Returns:
        str: Extension of the filename if valid.

    Raises:
        ValueError: If the extension is not a valid PDF type.
    """
    extension = filename.rsplit(".", 1)[-1].lower()
    if extension not in pdf_extensions:
        raise ValueError(
            f"Invalid pdf: {filename}. Allowed extensions: {pdf_extensions}"
        )
    return extension
