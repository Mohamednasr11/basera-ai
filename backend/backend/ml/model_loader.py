import threading
from pathlib import Path
from typing import Any

import joblib


class ModelLoadError(RuntimeError):
    pass


class ModelLoader:
    def __init__(self, model_path: Path):
        self.model_path = model_path
        self._model: Any | None = None
        self._lock = threading.Lock()

    def load(self) -> Any:
        if self._model is not None:
            return self._model
        with self._lock:
            if self._model is not None:
                return self._model
            if not self.model_path.is_file():
                raise ModelLoadError(f"Model file was not found: {self.model_path}")
            try:
                self._model = joblib.load(self.model_path)
            except Exception as exc:
                raise ModelLoadError("The trained model could not be loaded") from exc
        return self._model

    def is_ready(self) -> bool:
        try:
            model = self.load()
            return callable(getattr(model, "predict_proba", None))
        except ModelLoadError:
            return False
