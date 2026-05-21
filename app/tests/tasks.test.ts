import { describe, it, expect, afterAll } from 'vitest';
import request from 'supertest';
import { app } from '../src/index.js';
import { closeDb } from '../src/lib/db.js';

afterAll(() => {
  closeDb();
});

describe('GET /health', () => {
  it('returns 200 with status ok', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: 'ok' });
  });
});

describe('GET /tasks', () => {
  it('returns an array of tasks', async () => {
    const res = await request(app).get('/tasks');
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
  });
});

describe('POST /tasks', () => {
  it('creates a task and returns 201', async () => {
    const res = await request(app).post('/tasks').send({ title: '테스트 작업', done: false });
    expect(res.status).toBe(201);
    expect(res.body).toMatchObject({ title: '테스트 작업', done: 0 });
    expect(res.body.id).toBeTypeOf('number');
  });
});

describe('GET /tasks/:id', () => {
  it('returns 404 for missing id', async () => {
    const res = await request(app).get('/tasks/999999');
    expect(res.status).toBe(404);
  });
});

describe('PATCH /tasks/:id', () => {
  it('updates an existing task', async () => {
    const created = await request(app).post('/tasks').send({ title: '수정 대상' });
    const id = (created.body as { id: number }).id;

    const patched = await request(app).patch(`/tasks/${id}`).send({ done: true });
    expect(patched.status).toBe(200);
    expect(patched.body).toMatchObject({ id, done: 1 });
  });
});

// 5개 모두 통과 — 의도적 결함은 이 테스트가 잡지 않는 영역에 있음.
// 결함 6종(입력 검증·인증·DELETE 멱등·에러 처리·TODO·하드코딩)은 미니 ② `/codex:review`에서 발견.
