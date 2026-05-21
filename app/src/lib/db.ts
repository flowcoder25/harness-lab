import Database from 'better-sqlite3';
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';

// 의도적 결함 6 — 하드코딩: DB 경로가 코드에 박힘 (env로 빼지 않음)
const DB_PATH = './data/harness-lab.db';

mkdirSync(dirname(DB_PATH), { recursive: true });

export const db = new Database(DB_PATH);
db.pragma('journal_mode = WAL');

// 마이그레이션: 시작 시 자동 실행
db.exec(`
  CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    done INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );
`);

// 의도적 결함 6 — 하드코딩: 시드 데이터가 코드에 박힘
const count = db.prepare('SELECT COUNT(*) as n FROM tasks').get() as { n: number };
if (count.n === 0) {
  const seed = db.prepare('INSERT INTO tasks (title, done) VALUES (?, ?)');
  seed.run('첫 작업', 0);
  seed.run('두 번째 작업', 1);
  seed.run('세 번째 작업', 0);
}

export function closeDb(): void {
  db.close();
}
