import gradio as gr
from app.main import app as fastapi_app

# Mount FastAPI app directly onto Gradio interface for Hugging Face Spaces
demo = gr.mount_gradio_app(
    app=fastapi_app,
    blocks=gr.Blocks(title="Bassera AI — API Service"),
    path="/"
)

if __name__ == "__main__":
    demo.launch()
