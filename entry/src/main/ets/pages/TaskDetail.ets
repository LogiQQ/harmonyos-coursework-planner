import { common } from '@kit.AbilityKit';
import { Priority, Task, TaskFilter, dueText, priorityLabel, taskStatus } from '../model/Task';
import { TaskViewModel } from '../viewmodel/TaskViewModel';
import { ReminderResult, ReminderService } from '../service/ReminderService';
import { AMBER, CARD, FOREST, GOLD, INK, LINE, LIME, MINT, MUTED, PAPER, RED, ROSE } from '../components/Palette';
import { EmptyCard, PageBar, Tag } from '../components/PlannerComponents';

@ComponentV2
export struct TaskDetail {
  @Require @Param vm: TaskViewModel;
  @Require @Param paths: NavPathStack;
  @Param taskId: number = 0;
  @Local feedback: string = '';
  @Local feedbackIsError: boolean = false;
  @Local showSettings: boolean = false;
  @Local sending: boolean = false;
  private readonly reminder: ReminderService = new ReminderService();

  private get task(): Task | undefined {
    return this.vm.getTask(this.taskId);
  }

  private get status(): TaskFilter {
    const task = this.task;
    return task ? taskStatus(task, this.vm.now) : TaskFilter.Pending;
  }

  private get blocked(): boolean {
    return this.vm.writing || this.sending;
  }

  private async send(): Promise<void> {
    const task = this.task;
    if (!task || this.blocked) {
      return;
    }
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.sending = true;
    this.showSettings = false;
    this.feedback = '';
    const result = await this.reminder.send(context, task);
    this.sending = false;
    this.feedbackIsError = result !== ReminderResult.Sent;
    switch (result) {
      case ReminderResult.Sent:
        this.feedback = '已发送，请在系统通知中心查看。';
        break;
      case ReminderResult.Disabled:
        this.feedback = '通知权限未开启，可前往系统设置开启。';
        this.showSettings = true;
        break;
      default:
        this.feedback = '通知发送失败，请稍后重试。';
    }
  }

  private async openSettings(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    if (!(await this.reminder.openSettings(context))) {
      this.feedback = '请打开系统设置，在「通知」中找到「课业清单」。';
    }
  }

  private async toggle(): Promise<void> {
    const task = this.task;
    if (!task || this.blocked) {
      return;
    }
    this.showSettings = false;
    const changed = await this.vm.toggleDone(task);
    this.feedbackIsError = !changed;
    this.feedback = changed ? (task.done ? '已恢复为待办。' : '已标记完成。') : this.vm.writeError;
  }

  private confirmDelete(): void {
    const task = this.task;
    if (!task || this.blocked) {
      return;
    }
    this.getUIContext().showAlertDialog({
      title: '删除这项作业？',
      message: '「' + task.title + '」及其备注将被删除。',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '删除', fontColor: RED, action: () => {
        this.deleteTask(task.id);
      } }
    });
  }

  private async deleteTask(id: number): Promise<void> {
    if (await this.vm.delete(id)) {
      this.paths.pop();
    } else {
      this.feedbackIsError = true;
      this.feedback = this.vm.writeError;
    }
  }

  @Builder
  summary() {
    Column({ space: 12 }) {
      Row({ space: 7 }) {
        Tag({ label: this.status, color: this.status === TaskFilter.Overdue ? RED : FOREST,
          tint: this.status === TaskFilter.Overdue ? ROSE : LIME })
        Tag({ label: priorityLabel(this.task?.priority ?? Priority.Normal) + '优先级', color: AMBER, tint: GOLD })
      }.width('100%')
      Text(this.task?.title ?? '').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      Text(this.task?.course ?? '').fontSize(15).fontColor('#E1EBE3')
      Divider().color('#4E6D5F')
      Row() {
        Text('截止时间').fontSize(14).fontColor('#E1EBE3').layoutWeight(1)
        Text(this.task ? dueText(this.task.dueAt) : '').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      }.width('100%')
    }
    .alignItems(HorizontalAlign.Start).width('100%').padding(19).backgroundColor(FOREST).borderRadius(20)
    .id('taskDetail')
  }

  @Builder
  content() {
    this.summary()
    Column({ space: 7 }) {
      Text('备注').fontSize(16).fontWeight(FontWeight.Bold).fontColor(INK)
      Text(this.task?.note || '暂无备注').fontSize(15).fontColor(this.task?.note ? INK : MUTED)
    }
    .alignItems(HorizontalAlign.Start).width('100%').padding(15).borderRadius(16)
    .backgroundColor(CARD).border({ width: 1, color: LINE })

    Row({ space: 8 }) {
      Button(this.task?.done ? '恢复待办' : '标记完成')
        .id('toggleDone').layoutWeight(1).height(48).fontWeight(FontWeight.Bold)
        .backgroundColor(LIME).fontColor(FOREST).enabled(!this.blocked)
        .onClick(() => {
          this.toggle();
        })
      Button('编辑')
        .id('editTask').layoutWeight(1).height(48).backgroundColor(MINT).fontColor(FOREST)
        .enabled(!this.blocked).onClick(() => {
          this.feedback = '';
          this.showSettings = false;
          this.paths.pushPath({ name: 'Editor', param: this.taskId });
        })
    }.width('100%')
    Column({ space: 8 }) {
      Text('系统提醒').fontSize(16).fontWeight(FontWeight.Bold).fontColor(INK)
      Text('立即将此作业的截止时间发到系统通知中心。').fontSize(13).fontColor(MUTED)
      Button(this.sending ? '正在发送…' : '发送提醒')
        .id('sendReminder').width('100%').height(45).fontColor('#FFFFFF').backgroundColor(FOREST)
        .enabled(!this.blocked)
        .onClick(() => {
          this.send();
        })
      if (this.feedback) {
        Text(this.feedback).id('detailFeedback').width('100%').padding(9).borderRadius(9)
          .fontSize(13).fontColor(this.feedbackIsError ? RED : FOREST)
          .backgroundColor(this.feedbackIsError ? ROSE : MINT)
      }
      if (this.showSettings) {
        Button('打开系统设置').fontSize(14).fontColor(FOREST).backgroundColor(MINT)
          .height(44).id('openSettings').onClick(() => {
            this.openSettings();
          })
      }
    }
    .alignItems(HorizontalAlign.Start).width('100%').padding(15).borderRadius(16)
    .backgroundColor(CARD).border({ width: 1, color: LINE })

    Button('删除作业')
      .id('deleteTask').width('100%').height(45).backgroundColor(ROSE).fontColor(RED)
      .enabled(!this.blocked).onClick(() => this.confirmDelete())
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        PageBar({ title: '作业详情', back: () => {
          if (!this.blocked) {
            this.paths.pop();
          }
        } })
        Scroll() {
          Column({ space: 12 }) {
            if (this.vm.getTask(this.taskId)) {
              this.content()
            } else {
              EmptyCard({ title: '作业不存在', message: '请返回列表重新选择。' })
            }
          }.width('100%').padding({ bottom: 14 })
        }.width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
      }
      .width('100%').height('100%').constraintSize({ maxWidth: 600 })
      .padding({ left: 20, right: 20, top: 14 })
    }
    .backgroundColor(PAPER)
    .hideTitleBar(true)
    .onBackPressed(() => this.blocked)
  }
}
