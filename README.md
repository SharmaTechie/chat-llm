# Chat with your own data!

An app that lets you chat with your documents (PDFs); the app makes use of the OpenAI LLM using LangChain as the framework.

```
.
├── README.md
├── chat.py                             --> Main app
├── config.conf                         --> Configuration file that allows one to change the models etc
├── input_docs                          --> Document directory to store your PDFs
│   └── Python-ML.pdf
├── logs                                --> Log directory; app logs as well as user logs
├── requirements.txt                    
├── restart_service_on_changes.py       --> Restarts the `chat.py` if there are changes in the `input_docs` folder
└── translator_langchain.py             --> Used for supporting the translation of the queries
```

# How it works?

`chat.py` is the main app that connects to the LLM (OpenAI) based on the configuration that you give in the `config.conf` file.
First, we split the document based on the configurations and then create a database index which will be used later to query. The database that we use is a vector database called, 'ChromaDB'. This gets created when the script is executed for the first time. Also, for 'ChromaDB' to work, one needs to have a `Sqlite3 DB`, so make sure to install one.

Create a `.env` file and add your OpenAI API key as:

`OPENAI_API_KEY=sk-XYZ`

The app makes use of 'Gradio' framework; so make sure to run the following command to install the required libraries:

`pip install -r requirements.txt`

Once the required libraries are installed, you can start the application by:

`python3 chat.py`, will output the link which you can paste into your browser to access the app. The app listens on port `8081` by default, so open: `http://localhost:8081`.

The `chat.py` in turn makes use of `translator_langchain.py` to provide a translation feature.

In case, the user wants the indexing to be updated whenever there are changes to the `input_docs` like when a new PDF file is added/removed; the user can make use of `restart_service_on_changes.py` -- this will start the `chat.py` internally, so you need to make sure to close any previous running instance of `chat.py`.

Note: If you are using `restart_service_on_changes.py` --> then expect brief service disruption whenever there are changes to the `input_docs` folder as the script will stop the `chat.py` momentarily to index the new files.


# Running with Docker

## Prerequisites
- Docker Desktop (or Docker Engine)

## Build the image
```
docker build -t chat-docs-app .
```

## Run the container (recommended with volumes)

Set your API key via environment variable and mount local folders so your PDFs, DB, and logs persist across restarts.

Windows PowerShell:
```
docker run -p 8081:8081 -e OPENAI_API_KEY=sk-... ^
  -v ${PWD}/input_docs:/app/input_docs ^
  -v ${PWD}/db:/app/db ^
  -v ${PWD}/logs:/app/logs ^
  chat-docs-app
```

Linux/macOS:
```
docker run -p 8081:8081 -e OPENAI_API_KEY=sk-... \
  -v $(pwd)/input_docs:/app/input_docs \
  -v $(pwd)/db:/app/db \
  -v $(pwd)/logs:/app/logs \
  chat-docs-app
```

Open your browser at: `http://localhost:8081`.

Notes:
- The image exposes port `8081` and ensures `/app/input_docs`, `/app/db`, and `/app/logs` exist.
- The first run creates a ChromaDB in `/app/db/chroma/` based on PDFs in `/app/input_docs`.


# Running with Docker Compose

Create a `.env` file next to `docker-compose.yml`:
```
OPENAI_API_KEY=sk-...your key...
```

Start:
```
docker-compose up --build
```

This maps:
- `./input_docs` → `/app/input_docs`
- `./db` → `/app/db`
and exposes `8081:8081`.

Open: `http://localhost:8081`.


# Local Run (without Docker)

1. Create `.env` with your key:
```
OPENAI_API_KEY=sk-...your key...
```
2. Install dependencies:
```
python -m venv .venv
source .venv/bin/activate    # Windows PowerShell: .\.venv\Scripts\Activate.ps1
pip install --upgrade pip
pip install -r requirements.txt
```
3. Ensure folders exist and add PDFs:
```
mkdir -p logs db input_docs
```
4. Run:
```
python chat.py
```
5. Open: `http://localhost:8081`.

Troubleshooting:
- If you encounter SQLite issues on some Linux servers, consider uncommenting the `pysqlite3` shim in `chat.py`.
