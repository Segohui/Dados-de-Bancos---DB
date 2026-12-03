import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
SQL_DIR = BASE_DIR
DB_PATH = BASE_DIR / "dados_de_bancos.db"

SCHEMA_FILE = SQL_DIR / "schema.sql"
DATA_FILE = SQL_DIR / "data.sql"


def executar_script(conn: sqlite3.Connection, caminho: Path) -> None:
    if not caminho.exists():
        raise FileNotFoundError(f"Arquivo não encontrado: {caminho}")
    sql = caminho.read_text(encoding="utf-8")
    conn.executescript(sql)


def main() -> None:
    if DB_PATH.exists():
        DB_PATH.unlink()

    with sqlite3.connect(DB_PATH) as conn:
        conn.execute("PRAGMA foreign_keys = ON;")
        executar_script(conn, SCHEMA_FILE)
        executar_script(conn, DATA_FILE)
        conn.commit()

        print(f"Banco SQLite criado com sucesso em: {DB_PATH.name}")

if __name__ == "__main__":
    main()