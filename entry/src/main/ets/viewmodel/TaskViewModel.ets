import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { TaskRepository } from '../data/TaskRepository';
import { Task, TaskDraft, TaskStats, checkDraft, cleanDraft, sortTasks, summarize } from '../model/Task';

@ObservedV2
export class TaskViewModel {
  @Trace tasks: Task[] = [];
  @Trace loading: boolean = true;
  @Trace loadError: string = '';
  @Trace writing: boolean = false;
  @Trace writeError: string = '';
  @Trace now: number = Date.now();
  private readonly repository: TaskRepository = new TaskRepository();
  private initializing: boolean = false;

  @Computed
  get stats(): TaskStats {
    return summarize(this.tasks, this.now);
  }

  tick(): void {
    this.now = Date.now();
  }

  async load(context: common.UIAbilityContext): Promise<void> {
    if (this.initializing || this.writing) {
      return;
    }
    this.initializing = true;
    this.loading = true;
    this.loadError = '';
    try {
      this.tasks = sortTasks(await this.repository.list(context));
      this.tick();
    } catch (error) {
      hilog.error(0x1234, 'CourseList', '数据库读取失败 %{public}d', error.code ?? -1);
      this.loadError = '暂时无法读取作业，请重试';
    } finally {
      this.initializing = false;
      this.loading = false;
    }
  }

  getTask(id: number): Task | undefined {
    return this.tasks.find((task: Task) => task.id === id);
  }

  async save(input: TaskDraft, id: number): Promise<boolean> {
    if (this.writing || this.loading) {
      return false;
    }
    const draft = cleanDraft(input);
    this.writeError = checkDraft(draft);
    const previous = this.getTask(id);
    if (id > 0 && !previous) {
      this.writeError = '这条作业已不存在';
    }
    if (this.writeError) {
      return false;
    }
    return this.write(async () => {
      const saved = await this.repository.save(draft, previous);
      this.merge(saved);
    });
  }

  async toggleDone(task: Task): Promise<boolean> {
    return this.write(async () => {
      const updatedAt = Date.now();
      await this.repository.setDone(task.id, !task.done, updatedAt);
      const updated: Task = {
        id: task.id, title: task.title, course: task.course, dueAt: task.dueAt,
        priority: task.priority, done: !task.done, note: task.note,
        createdAt: task.createdAt, updatedAt: updatedAt
      };
      this.merge(updated);
    });
  }

  async delete(id: number): Promise<boolean> {
    return this.write(async () => {
      await this.repository.delete(id);
      this.tasks = this.tasks.filter((task: Task) => task.id !== id);
    });
  }

  private merge(task: Task): void {
    const otherTasks = this.tasks.filter((current: Task) => current.id !== task.id);
    this.tasks = sortTasks(otherTasks.concat(task));
  }

  private async write(operation: () => Promise<void>): Promise<boolean> {
    if (this.writing || this.loading) {
      return false;
    }
    this.writing = true;
    this.writeError = '';
    try {
      await operation();
      this.tick();
      return true;
    } catch (error) {
      hilog.error(0x1234, 'CourseList', '数据库写入失败 %{public}d', error.code ?? -1);
      this.writeError = '保存更改失败，请重试';
      return false;
    } finally {
      this.writing = false;
    }
  }
}
