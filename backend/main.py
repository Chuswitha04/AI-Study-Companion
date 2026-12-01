
from pathlib import Path
import sqlite3

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="AI-Study-Companion API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Store the backend database next to this Python file.
DATABASE = str(Path(__file__).resolve().parent / "study_companion.db")


def get_connection():
    connection = sqlite3.connect(DATABASE)
    connection.row_factory = sqlite3.Row
    return connection


def create_table():
    connection = get_connection()

    try:
        connection.execute("""
            CREATE TABLE IF NOT EXISTS notes (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                title TEXT NOT NULL,
                subject TEXT NOT NULL,
                content TEXT NOT NULL,
                createdAt TEXT NOT NULL
            )
        """)

        connection.execute("""
            CREATE INDEX IF NOT EXISTS idx_notes_subject
            ON notes(subject)
        """)

        connection.commit()
    finally:
        connection.close()


create_table()


class Note(BaseModel):
    title: str = Field(min_length=1)
    subject: str = Field(min_length=1)
    content: str = Field(min_length=1)
    createdAt: str = Field(min_length=1)


@app.get("/")
def home():
    return {
        "message": "Welcome to AI-Study-Companion Backend API"
    }


@app.get("/health")
def health():
    return {
        "status": "healthy",
        "application": "AI-Study-Companion"
    }


@app.get("/notes")
def get_notes():
    connection = get_connection()

    try:
        notes = connection.execute(
            "SELECT * FROM notes ORDER BY id DESC"
        ).fetchall()

        return [dict(note) for note in notes]
    finally:
        connection.close()


@app.post("/notes", status_code=201)
def create_note(note: Note):
    if not note.title.strip() or not note.subject.strip() \
            or not note.content.strip():
        raise HTTPException(
            status_code=422,
            detail="Title, subject and content cannot be empty."
        )

    connection = get_connection()

    try:
        cursor = connection.execute(
            """
            INSERT INTO notes (title, subject, content, createdAt)
            VALUES (?, ?, ?, ?)
            """,
            (
                note.title.strip(),
                note.subject.strip(),
                note.content.strip(),
                note.createdAt,
            )
        )

        connection.commit()

        return {
            "message": "Note created successfully",
            "id": cursor.lastrowid,
        }
    finally:
        connection.close()


@app.put("/notes/{note_id}")
def update_note(note_id: int, note: Note):
    if not note.title.strip() or not note.subject.strip() \
            or not note.content.strip():
        raise HTTPException(
            status_code=422,
            detail="Title, subject and content cannot be empty."
        )

    connection = get_connection()

    try:
        cursor = connection.execute(
            """
            UPDATE notes
            SET title = ?, subject = ?, content = ?, createdAt = ?
            WHERE id = ?
            """,
            (
                note.title.strip(),
                note.subject.strip(),
                note.content.strip(),
                note.createdAt,
                note_id,
            )
        )

        connection.commit()

        if cursor.rowcount == 0:
            raise HTTPException(
                status_code=404,
                detail="Note not found"
            )

        return {"message": "Note updated successfully"}
    finally:
        connection.close()


@app.delete("/notes/{note_id}")
def delete_note(note_id: int):
    connection = get_connection()

    try:
        cursor = connection.execute(
            "DELETE FROM notes WHERE id = ?",
            (note_id,)
        )

        connection.commit()

        if cursor.rowcount == 0:
            raise HTTPException(
                status_code=404,
                detail="Note not found"
            )

        return {"message": "Note deleted successfully"}
    finally:
        connection.close()
