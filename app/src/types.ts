export interface Task {
  id: number;
  title: string;
  done: 0 | 1;
  created_at: string;
}

export interface CreateTaskInput {
  title: string;
  done?: boolean;
}

export interface UpdateTaskInput {
  title?: string;
  done?: boolean;
}
