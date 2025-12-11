from fastapi import FastAPI, UploadFile, File, HTTPException
from faster_whisper import WhisperModel
import shutil
import os
import subprocess
import logging
import traceback

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI()

# Using "small" model for better performance on CPU. 
# Options: tiny, base, small, medium, large-v3
model = WhisperModel("small", device="cpu", compute_type="int8")

def convert_audio_to_wav(input_path: str, output_path: str):
    """Convert audio to WAV format using ffmpeg"""
    try:
        cmd = [
            "ffmpeg",
            "-i", input_path,
            "-ar", "16000",  # 16kHz sample rate
            "-ac", "1",       # mono
            "-c:a", "pcm_s16le",  # 16-bit PCM
            "-y",  # overwrite output
            output_path
        ]
        subprocess.run(cmd, check=True, capture_output=True)
        return True
    except subprocess.CalledProcessError as e:
        logger.error(f"FFmpeg conversion failed: {e.stderr.decode()}")
        return False

@app.post("/transcribe")
async def transcribe_audio(file: UploadFile = File(...)):
    temp_input = f"temp_input_{file.filename}"
    temp_wav = "temp_converted.wav"
    
    try:
        logger.info(f"Received file: {file.filename}, content_type: {file.content_type}")
        
        # Save uploaded file
        with open(temp_input, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        file_size = os.path.getsize(temp_input)
        logger.info(f"Saved file size: {file_size} bytes")

        # DEBUG: Check file type
        try:
            # Read first few bytes
            with open(temp_input, "rb") as f:
                header = f.read(16)
            logger.info(f"File header bytes: {header.hex()}")
            
            # Run 'file' command
            file_cmd = ["file", temp_input]
            result = subprocess.run(file_cmd, capture_output=True, text=True)
            logger.info(f"File command output: {result.stdout.strip()}")
        except Exception as e:
            logger.error(f"Debug check failed: {e}")
        
        # Convert to WAV format
        if not convert_audio_to_wav(temp_input, temp_wav):
            # Don't delete on failure so we can inspect
            raise HTTPException(status_code=400, detail="Failed to convert audio file")
        
        logger.info("Audio converted successfully")
        
        # Transcribe
        segments, info = model.transcribe(temp_wav, language="ar")
        
        full_text = ""
        for segment in segments:
            full_text += segment.text + " "
        
        logger.info(f"Transcription completed: {full_text.strip()}")
        
        return {
            "text": full_text.strip()
        }
    
    except Exception as e:
        logger.error(f"Transcription error: {str(e)}")
        logger.error(traceback.format_exc())
        raise HTTPException(status_code=500, detail=str(e))
    
    finally:
        # Cleanup
        for f in [temp_input, temp_wav]:
            if os.path.exists(f):
                os.remove(f)
