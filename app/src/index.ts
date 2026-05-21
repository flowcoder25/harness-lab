import express from 'express';
import healthRouter from './routes/health.js';
import tasksRouter from './routes/tasks.js';

const app = express();

app.use(express.json());

// 의도적 결함 4 — 전역 에러 처리 없음
// DB 예외가 그대로 raw로 노출됨 (스택 트레이스 포함)
// 정석은 app.use((err, req, res, next) => { ... }) 미들웨어 추가

app.use(healthRouter);
app.use(tasksRouter);

const PORT = 3000;

app.listen(PORT, () => {
  console.log(`harness-lab app listening on http://localhost:${PORT}`);
});

export { app };
