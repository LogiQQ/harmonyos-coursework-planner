import {
  COURSE_LIMIT, NOTE_LIMIT, PRIORITIES, Priority, TITLE_LIMIT, TaskDraft,
  dateText, defaultDueDate, priorityLabel, timeText
} from '../model/Task';
import { TaskViewModel } from '../viewmodel/TaskViewModel';
import { CARD, FOREST, INK, LINE, LIME, MINT, MUTED, PAPER, RED, ROSE } from '../components/Palette';
import { EmptyCard, PageBar } from '../components/PlannerComponents';

@ComponentV2
export struct TaskEditor {
  @Require @Param vm: TaskViewModel;
  @Require @Param paths: NavPathStack;
  @Param taskId: number = 0;
  @Local title: string = '';
  @Local course: string = '';
  @Local dueAt: number = defaultDueDate();
  @Local priority: Priority = Priority.Normal;
  @Local note: string = '';
  @Local errorText: string = '';
  @Local missing: boolean = false;

  aboutToAppear(): void {
    const task = this.vm.getTask(this.taskId);
    if (task) {
      this.title = task.title;
      this.course = task.course;
      this.dueAt = task.dueAt;
      this.priority = task.priority;
      this.note = task.note;
    }
    this.missing = this.taskId !== 0 && !task;
  }

  private changeDate(): void {
    this.getUIContext().showDatePickerDialog({
      start: new Date(2000, 0, 1),
      end: new Date(2099, 11, 31),
      selected: new Date(this.dueAt),
      onDateAccept: (value: Date) => {
        const current = new Date(this.dueAt);
        current.setFullYear(value.getFullYear(), value.getMonth(), value.getDate());
        this.dueAt = current.getTime();
      }
    });
  }

  private changeTime(): void {
    this.getUIContext().showTimePickerDialog({
      selected: new Date(this.dueAt),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => {
        const current = new Date(this.dueAt);
        current.setHours(value.hour, value.minute, 0, 0);
        this.dueAt = current.getTime();
      }
    });
  }

  private async save(): Promise<void> {
    this.getUIContext().getFocusController().clearFocus();
    const draft: TaskDraft = {
      title: this.title, course: this.course, dueAt: this.dueAt, priority: this.priority, note: this.note
    };
    if (await this.vm.save(draft, this.taskId)) {
      this.paths.pop();
    } else {
      this.errorText = this.vm.writeError;
    }
  }

  @Builder
  label(value: string) {
    Text(value).fontSize(14).fontWeight(FontWeight.Bold).fontColor(INK)
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        PageBar({ title: this.taskId === 0 ? '新建作业' : '编辑作业', back: () => {
          if (!this.vm.writing) {
            this.paths.pop();
          }
        } })
        if (this.missing) {
          EmptyCard({ title: '作业不存在', message: '请返回列表重新选择。' })
        } else {
          Scroll() {
            Column({ space: 10 }) {
              this.label('作业标题 · 必填')
              TextInput({ text: this.title, placeholder: '输入需要完成的事项' })
                .id('titleInput').fontColor(INK).backgroundColor(CARD).height(46)
                .borderRadius(11).border({ width: 1, color: LINE }).fontSize(15).maxLength(TITLE_LIMIT)
                .onChange((value: string) => {
                  this.title = value;
                  this.errorText = '';
                })
              this.label('课程 · 必填')
              TextInput({ text: this.course, placeholder: '输入课程名称' })
                .id('courseInput').fontColor(INK).backgroundColor(CARD).height(46)
                .borderRadius(11).border({ width: 1, color: LINE }).fontSize(15).maxLength(COURSE_LIMIT)
                .onChange((value: string) => {
                  this.course = value;
                  this.errorText = '';
                })
              this.label('截止时间')
              Row({ space: 8 }) {
                Button(dateText(this.dueAt) + ' ▾')
                  .type(ButtonType.Normal).borderRadius(11)
                  .layoutWeight(2).height(46).fontColor(FOREST).backgroundColor(MINT).id('datePicker')
                  .onClick(() => this.changeDate())
                Button(timeText(this.dueAt) + ' ▾')
                  .type(ButtonType.Normal).borderRadius(11)
                  .layoutWeight(1).height(46).fontColor(FOREST).backgroundColor(MINT).id('timePicker')
                  .onClick(() => this.changeTime())
              }.width('100%')
              this.label('优先级')
              Row({ space: 7 }) {
                ForEach(PRIORITIES, (item: Priority) => {
                  Button(priorityLabel(item))
                    .type(ButtonType.Normal).borderRadius(11).layoutWeight(1).height(43).fontSize(14)
                    .fontColor(this.priority === item ? '#FFFFFF' : FOREST)
                    .backgroundColor(this.priority === item ? FOREST : MINT)
                    .accessibilityDescription(this.priority === item ? '已选中' : '')
                    .id('priority_' + item)
                    .onClick(() => this.priority = item)
                })
              }.width('100%')
              this.label('备注')
              TextArea({ text: this.note, placeholder: '提交方式、范围或其他要求' })
                .id('noteInput').fontColor(INK).backgroundColor(CARD).height(90)
                .borderRadius(11).border({ width: 1, color: LINE }).fontSize(15).maxLength(NOTE_LIMIT)
                .onChange((value: string) => this.note = value)
              if (this.errorText) {
                Text(this.errorText)
                  .id('editorError').width('100%').padding(10).borderRadius(10)
                  .backgroundColor(ROSE).fontColor(RED).fontSize(14)
              }
            }
            .width('100%').alignItems(HorizontalAlign.Start).padding({ bottom: 4 })
          }
          .width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
          Button(this.vm.writing ? '正在保存…' : '保存作业')
            .id('saveTask').width('100%').height(48)
            .fontWeight(FontWeight.Bold).fontColor(FOREST).backgroundColor(LIME)
            .enabled(!this.vm.writing)
            .onClick(() => {
              this.save();
            })
        }
      }
      .width('100%').height('100%').constraintSize({ maxWidth: 600 })
      .padding({ left: 20, right: 20, top: 14, bottom: 16 })
    }
    .backgroundColor(PAPER)
    .hideTitleBar(true)
    .onBackPressed(() => this.vm.writing)
  }
}
