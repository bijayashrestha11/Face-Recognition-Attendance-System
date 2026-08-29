import logging
import time
from threading import Thread

logger = logging.getLogger(__name__)


class WebcamVideoStream:
    def __init__(self, src=0, time=5):
        import cv2

        self.stream = cv2.VideoCapture(src)
        (self.grabbed, self.frame) = self.stream.read()
        self.stopped = False
        self.time = time * 60

    def start(self):
        Thread(target=self.update, args=()).start()
        return self

    def update(self):
        start_time = time.time()
        while True:
            if self.stopped:
                self.stream.release()
                return
            (self.grabbed, self.frame) = self.stream.read()
            end_time = time.time()
            elapsed = end_time - start_time
            logger.debug("Elapsed: %.1f / %.1f seconds", elapsed, self.time)
            if elapsed > float(self.time):
                self.stop()

    def read(self):
        return self.frame

    def stop(self):
        self.stopped = True
