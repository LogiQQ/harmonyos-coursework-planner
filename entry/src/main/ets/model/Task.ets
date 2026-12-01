export enum Priority {
  Normal = 0,
  Important = 1,
  Urgent = 2
}

export enum TaskFilter {
  All = '全部',
  Pending = '待完成',
  Overdue = '已逾期',
  Done = '已完成'
}

export interface TaskDraft {
  title: string;
  course: string;
  dueAt: number;
  priority: Priority;
  note: string;
}

export interface Task extends TaskDraft {
  id: number;
  done: boolean;
  createdAt: number;
  updatedAt: number;
}

export interface TaskStats {
  total: number;
  pending: number;
  overdue: number;
  done: number;
  percent: number;
}

export interface CourseStats {
  name: string;
  total: number;
  done: number;
}

export const TITLE_LIMIT = 36;
export const COURSE_LIMIT = 20;
export const NOTE_LIMIT = 300;
export const FILTERS: TaskFilter[] = [TaskFilter.All, TaskFilter.Pending, TaskFilter.Overdue, TaskFilter.Done];
export const PRIORITIES: Priority[] = [Priority.Normal, Priority.Important, Priority.Urgent];

export function priorityLabel(priority: Priority): string {
  return ['普通', '重要', '紧急'][priority];
}

export function taskStatus(task: Task, now: number): TaskFilter {
  if (task.done) {
    return TaskFilter.Done;
  }
  return task.dueAt <= now ? TaskFilter.Overdue : TaskFilter.Pending;
}

export function sortTasks(tasks: Task[]): Task[] {
  return tasks.slice().sort((a, b) =>
    Number(a.done) - Number(b.done) || a.dueAt - b.dueAt || b.priority - a.priority || b.id - a.id);
}

export function matches(task: Task, filter: TaskFilter, query: string, now: number): boolean {
  const term = query.trim().toLowerCase();
  return (filter === TaskFilter.All || taskStatus(task, now) === filter) &&
    (task.title.toLowerCase().includes(term) || task.course.toLowerCase().includes(term));
}

export function summarize(tasks: Task[], now: number): TaskStats {
  let done = 0;
  let overdue = 0;
  for (const task of tasks) {
    if (task.done) {
      done++;
    } else if (task.dueAt <= now) {
      overdue++;
    }
  }
  return {
    total: tasks.length,
    pending: tasks.length - done - overdue,
    overdue: overdue,
    done: done,
    percent: tasks.length === 0 ? 0 : Math.round(done * 100 / tasks.length)
  };
}

export function summarizeCourses(tasks: Task[]): CourseStats[] {
  const groups = new Map<string, CourseStats>();
  for (const task of tasks) {
    const group = groups.get(task.course) ?? { name: task.course, total: 0, done: 0 } as CourseStats;
    group.total++;
    group.done += Number(task.done);
    groups.set(task.course, group);
  }
  return Array.from(groups.values()).sort((a, b) => b.total - a.total || a.name.localeCompare(b.name));
}

export function cleanDraft(draft: TaskDraft): TaskDraft {
  return {
    title: draft.title.trim(),
    course: draft.course.trim(),
    dueAt: draft.dueAt,
    priority: draft.priority,
    note: draft.note.trim()
  };
}

export function checkDraft(draft: TaskDraft): string {
  if (draft.title.length === 0 || draft.title.length > TITLE_LIMIT) {
    return '请输入 1–36 个字符的作业标题';
  }
  if (draft.course.length === 0 || draft.course.length > COURSE_LIMIT) {
    return '请输入 1–20 个字符的课程名称';
  }
  if (!Number.isFinite(draft.dueAt) || draft.dueAt <= 0 || !PRIORITIES.includes(draft.priority)) {
    return '请检查截止时间和优先级';
  }
  return draft.note.length > NOTE_LIMIT ? '备注不能超过 300 个字符' : '';
}

function pad(value: number): string {
  return value.toString().padStart(2, '0');
}

export function defaultDueDate(): number {
  const date = new Date();
  date.setDate(date.getDate() + 1);
  date.setHours(23, 59, 0, 0);
  return date.getTime();
}

export function dateText(timestamp: number): string {
  const date = new Date(timestamp);
  return date.getFullYear() + '-' + pad(date.getMonth() + 1) + '-' + pad(date.getDate());
}

export function timeText(timestamp: number): string {
  const date = new Date(timestamp);
  return pad(date.getHours()) + ':' + pad(date.getMinutes());
}

export function dueText(timestamp: number): string {
  return dateText(timestamp) + '  ' + timeText(timestamp);
}
