import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { Priority, Task, TaskDraft } from '../model/Task';

const TABLE = 'tasks';
const COLUMNS = ['id', 'title', 'course', 'due_at', 'priority', 'done', 'note', 'created_at', 'updated_at'];
const CREATE_TABLE = `CREATE TABLE IF NOT EXISTS tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL CHECK(length(trim(title)) BETWEEN 1 AND 36),
  course TEXT NOT NULL CHECK(length(trim(course)) BETWEEN 1 AND 20),
  due_at INTEGER NOT NULL,
  priority INTEGER NOT NULL CHECK(priority IN (0, 1, 2)),
  done INTEGER NOT NULL CHECK(done IN (0, 1)),
  note TEXT NOT NULL CHECK(length(note) <= 300),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)`;

export class TaskRepository {
  private store?: relationalStore.RdbStore;

  async list(context: common.UIAbilityContext): Promise<Task[]> {
    if (!this.store) {
      const config: relationalStore.StoreConfig = {
        name: 'coursework.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store = await relationalStore.getRdbStore(context, config);
      await store.execute(CREATE_TABLE);
      this.store = store;
    }

    const result = await this.store.query(new relationalStore.RdbPredicates(TABLE), COLUMNS);
    const tasks: Task[] = [];
    try {
      while (result.goToNextRow()) {
        tasks.push({
          id: result.getLong(0),
          title: result.getString(1),
          course: result.getString(2),
          dueAt: result.getLong(3),
          priority: result.getLong(4) as Priority,
          done: result.getLong(5) === 1,
          note: result.getString(6),
          createdAt: result.getLong(7),
          updatedAt: result.getLong(8)
        });
      }
      return tasks;
    } finally {
      result.close();
    }
  }

  async save(draft: TaskDraft, previous?: Task): Promise<Task> {
    const store = this.requireStore();
    const now = Date.now();
    const values: relationalStore.ValuesBucket = {
      title: draft.title, course: draft.course, due_at: draft.dueAt, priority: draft.priority,
      note: draft.note, updated_at: now
    };
    let id: number;
    if (previous) {
      id = previous.id;
      this.expectOne(await store.update(values, this.byId(id)));
    } else {
      values['done'] = 0;
      values['created_at'] = now;
      id = await store.insert(TABLE, values);
      if (id <= 0) {
        throw new Error('Insert did not return a row ID');
      }
    }

    return {
      id: id, title: draft.title, course: draft.course, dueAt: draft.dueAt, priority: draft.priority,
      note: draft.note, done: previous?.done ?? false, createdAt: previous?.createdAt ?? now, updatedAt: now
    };
  }

  async setDone(id: number, done: boolean, updatedAt: number): Promise<void> {
    const values: relationalStore.ValuesBucket = { done: Number(done), updated_at: updatedAt };
    this.expectOne(await this.requireStore().update(values, this.byId(id)));
  }

  async delete(id: number): Promise<void> {
    this.expectOne(await this.requireStore().delete(this.byId(id)));
  }

  private byId(id: number): relationalStore.RdbPredicates {
    return new relationalStore.RdbPredicates(TABLE).equalTo('id', id);
  }

  private expectOne(count: number): void {
    if (count !== 1) {
      throw new Error('Expected exactly one task row');
    }
  }

  private requireStore(): relationalStore.RdbStore {
    if (!this.store) {
      throw new Error('Task store has not opened');
    }
    return this.store;
  }
}
