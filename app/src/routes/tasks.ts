import { Router, type Request, type Response } from 'express';
import { db } from '../lib/db.js';
import type { Task, CreateTaskInput, UpdateTaskInput } from '../types.js';

const router = Router();

// GET /tasks — 목록
// 의도적 결함 2 — 인증 없음 (모든 엔드포인트 공개)
router.get('/tasks', (_req: Request, res: Response) => {
  const tasks = db.prepare('SELECT * FROM tasks ORDER BY id DESC').all() as Task[];
  res.json(tasks);
});

// POST /tasks — 생성
router.post('/tasks', (req: Request, res: Response) => {
  const { title, done } = req.body as CreateTaskInput;

  // 의도적 결함 1 — 입력 검증 없음
  // title이 빈 문자열이거나 undefined여도 DB에 그대로 들어감
  // SQL 인젝션은 prepare로 막혀 있지만, 비즈니스 검증이 없음
  const stmt = db.prepare('INSERT INTO tasks (title, done) VALUES (?, ?)');
  const result = stmt.run(title, done ? 1 : 0);

  // TODO: validate title length and content properly
  const created = db.prepare('SELECT * FROM tasks WHERE id = ?').get(result.lastInsertRowid) as Task;
  res.status(201).json(created);
});

// GET /tasks/:id — 조회
router.get('/tasks/:id', (req: Request, res: Response) => {
  const task = db.prepare('SELECT * FROM tasks WHERE id = ?').get(req.params.id) as Task | undefined;
  if (!task) {
    return res.status(404).json({ error: 'not found' });
  }
  return res.json(task);
});

// PATCH /tasks/:id — 수정
router.patch('/tasks/:id', (req: Request, res: Response) => {
  const { title, done } = req.body as UpdateTaskInput;
  const task = db.prepare('SELECT * FROM tasks WHERE id = ?').get(req.params.id) as Task | undefined;

  if (!task) {
    return res.status(404).json({ error: 'not found' });
  }

  const newTitle = title ?? task.title;
  const newDone = done !== undefined ? (done ? 1 : 0) : task.done;

  db.prepare('UPDATE tasks SET title = ?, done = ? WHERE id = ?').run(newTitle, newDone, req.params.id);
  const updated = db.prepare('SELECT * FROM tasks WHERE id = ?').get(req.params.id) as Task;
  return res.json(updated);
});

// DELETE /tasks/:id — 삭제
// 의도적 결함 3 — 없는 id 에도 200 반환 (멱등 보장 안 함)
router.delete('/tasks/:id', (req: Request, res: Response) => {
  db.prepare('DELETE FROM tasks WHERE id = ?').run(req.params.id);
  res.json({ deleted: true });  // 없는 id에도 항상 success
});

export default router;
