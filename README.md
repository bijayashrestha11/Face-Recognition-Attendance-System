# Face Recognition Attendance System

An automated attendance tracking system that uses **face recognition** powered by deep learning to identify students and record their attendance in real time. Built with a **Flask** REST API backend and a **Flutter** cross-platform frontend.

---

## Screenshots

<p align="center">
  <img src="Screenshots/Login and Register Interface.png" width="250" alt="Login & Register" />
  &nbsp;&nbsp;
  <img src="Screenshots/Dashboard.png" width="250" alt="Dashboard" />
  &nbsp;&nbsp;
  <img src="Screenshots/training_interface.png" width="250" alt="Training Interface" />
</p>

<p align="center">
  <img src="Screenshots/students_info.png" width="350" alt="Student Info" />
  &nbsp;&nbsp;
  <img src="Screenshots/attendance_list.png" width="350" alt="Attendance List" />
</p>

---

## Features

- **Real-time Face Recognition** — Detects and identifies faces from a live camera feed using MTCNN and a trained classifier
- **Automated Attendance Logging** — Automatically marks attendance when a recognized face is detected
- **Model Training Pipeline** — Train a custom face classifier with your own dataset via Google Colab
- **User Authentication** — Secure JWT-based login and registration system
- **Student Management** — Add, view, and manage student records
- **Attendance Reports** — View attendance history and logs
- **Cross-Platform Frontend** — Flutter app that runs on Android, iOS, and Web

---

## Tech Stack

| Layer        | Technology                                                  |
|--------------|-------------------------------------------------------------|
| **Frontend** | Flutter (Dart)                                              |
| **Backend**  | Python, Flask, Flask-RESTful                                |
| **Database** | MongoDB (via PyMongo)                                       |
| **ML/AI**    | TensorFlow, Keras, scikit-learn, MTCNN, OpenCV              |
| **Auth**     | JWT (Flask-JWT-Extended), Bcrypt                            |
| **Realtime** | Flask-SocketIO                                              |

---

## Project Structure

```
Face-Recognition-Attendance-System/
├── Backend/
│   ├── main.py                  # Flask app entry point
│   ├── database.py              # MongoDB abstraction layer
│   ├── requirements.txt         # Python dependencies
│   ├── run.sh                   # Startup script
│   ├── auth/                    # Authentication routes & logic
│   ├── attendance/              # Attendance routes & logic
│   ├── train/                   # Model training routes & logic
│   ├── utils/                   # Face recognition, webcam, helpers
│   ├── datasets/                # Training datasets
│   └── uploads/                 # Temporary uploaded files
├── Frontend/
│   ├── lib/                     # Flutter source code
│   │   ├── main.dart
│   │   ├── UI/                  # Screen layouts
│   │   ├── providers/           # State management
│   │   ├── widgets/             # Reusable components
│   │   └── constants.dart       # App constants
│   ├── pubspec.yaml             # Flutter dependencies
│   └── assets/                  # Images & static files
└── Screenshots/                 # App screenshots
```

---

## Getting Started

### Prerequisites

- **Python 3.9+** and `pip` (3.9–3.12 if installing the TensorFlow-based ML stack)
- **Flutter SDK** (>= 2.15.1)
- **MongoDB** instance (local or cloud)

### 1. Train the Face Classifier

Use the provided [Google Colab Notebook](https://colab.research.google.com/drive/1D4Nn5ToPBbovpEjdnrVRMvqVe1sQkPuD?usp=sharing) to train a face classifier with your own images.

Organize your training images in Google Drive like this:

```
Your Drive/
└── project/
    └── datasets/
        ├── train/
        │   ├── LABEL_1/       # e.g. 075BCT001
        │   │   ├── img1.jpg   # ~20 training images per person
        │   │   └── img2.jpg
        │   └── LABEL_2/
        │       ├── img1.jpg
        │       └── img2.jpg
        └── val/
            ├── LABEL_1/       # ~8 validation images per person
            │   ├── img1.jpg
            │   └── img2.jpg
            └── LABEL_2/
                ├── img1.jpg
                └── img2.jpg
```

After training, download these files from `gdrive/My Drive/project` into the `Backend/` directory:
- `model.sav`
- `datasets-embeddings.npz`

### 2. Backend Setup

```bash
cd Backend
python3 -m venv .venv
source .venv/bin/activate

# Core API only (auth, attendance CRUD):
pip install -r requirements.txt

# Or, everything including the face-recognition/training stack
# (needs a Python version with TensorFlow wheels, 3.9–3.12):
pip install -r requirements-ml.txt

# Optional: copy and edit environment variables
cp .env.example .env

source ./run.sh
```

The API server will start at `http://0.0.0.0:5000`. MongoDB must be
running (default `mongodb://localhost:27017`, override with `MONGO_URI`) —
the server boots without it, but data routes will return errors until it
is available.

### 3. Frontend Setup

```bash
cd Frontend
flutter pub get
flutter run
```

---

## API Endpoints

| Method | Endpoint              | Description                    |
|--------|-----------------------|--------------------------------|
| GET    | `/`                   | Health check                   |
| GET    | `/face/<imagename>`   | Retrieve a detected face image |
| POST   | `/user/register`      | Register a new teacher account |
| POST   | `/user/login`         | Log in, returns JWT tokens     |
| POST   | `/user/refresh`       | Refresh the access token       |
| POST   | `/user/logout`        | Revoke the current token       |
| GET    | `/api/userinfo`       | Logged-in teacher's profile    |
| POST   | `/api/takeattendance` | Start webcam attendance session|
| GET    | `/api/getattendancelist` | Dates with attendance for a class/subject |
| GET    | `/api/getattendance`  | Attendees for a specific date  |
| GET    | `/api/getinfo`        | Per-student attendance counts  |
| GET    | `/api/getstream/<time>` | Live webcam MJPEG stream     |
| POST   | `/train/check`        | Detect faces in uploaded images|
| POST   | `/train/upload`       | Upload labeled training images |
| POST   | `/train/start`        | Start model training           |

---

## Contributors

- [Aaditya Subedi](https://github.com/AadityaSubedi)
- [Arpan Gyawali](https://github.com/ArpanGyawali)
- [Bijay Shrestha](https://github.com/bijayashrestha11)
- [Bidhan Khatiwada](https://github.com/Bidhan123)
