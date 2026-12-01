import {
  Task, TaskFilter, TaskStats, FILTERS, Priority, dueText, matches, priorityLabel, summarize, taskStatus
} from '../model/Task';
import { TaskViewModel } from '../viewmodel/TaskViewModel';
import { AMBER, CARD, FOREST, GOLD, INK, LIME, LINE, MINT, MUTED, PAPER, RED, ROSE } from '../components/Palette';
import { EmptyCard, Tag } from '../components/PlannerComponents';

@ComponentV2
export struct Dashboard {
  @Require @Param vm: TaskViewModel;
  @Require @Param paths: NavPathStack;
  @Event retry: () => void = () => {};
  @Local filter: TaskFilter = TaskFilter.All;
  @Local query: string = '';

  private visibleTasks(): Task[] {
    return this.vm.tasks.filter((task: Task) => matches(task, this.filter, this.query, this.vm.now));
  }

  @Builder
  progressCard(stats: TaskStats) {
    Column({ space: 10 }) {
      Row() {
        Text('我的进度').fontSize(15).fontWeight(FontWeight.Medium).fontColor(LIME).layoutWeight(1)
        Button('查看统计 ›')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .backgroundColor('#315647')
          .height(38)
          .id('openStats')
          .onClick(() => this.paths.pushPath({ name: 'Stats' }))
      }.width('100%')
      Row({ space: 8 }) {
        Text(stats.percent + '%')
          .fontSize(44).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
        Text(stats.done + ' / ' + stats.total + ' 项已完成')
          .fontSize(14).fontColor('#DBE8DA').padding({ bottom: 6 })
      }.width('100%').alignItems(VerticalAlign.Bottom)
      Progress({ value: stats.percent, total: 100, type: ProgressType.Linear })
        .color(LIME)
        .backgroundColor('#4C6A5C')
        .style({ strokeWidth: 7 })
        .width('100%')
    }
    .width('100%')
    .padding({ top: 13, bottom: 20, left: 18, right: 18 })
    .borderRadius(22)
    .backgroundColor(FOREST)
  }

  @Builder
  taskCard(task: Task) {
    Row({ space: 11 }) {
      Column()
        .width(4)
        .height(58)
        .borderRadius(3)
        .backgroundColor(task.done ? '#A7B8A8' : task.priority === Priority.Urgent ? '#D88873' :
          task.priority === Priority.Important ? '#DAB65B' : '#92B593')
      Column({ space: 6 }) {
        Row({ space: 6 }) {
          Text(task.course)
            .fontSize(13).fontColor(MUTED).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (taskStatus(task, this.vm.now) === TaskFilter.Overdue) {
            Tag({ label: '已逾期', color: RED, tint: ROSE })
          } else if (task.done) {
            Tag({ label: '已完成' })
          } else if (task.priority !== Priority.Normal) {
            Tag({ label: priorityLabel(task.priority), color: AMBER, tint: GOLD })
          }
        }.width('100%')
        Text(task.title).fontSize(17).fontColor(INK).fontWeight(FontWeight.Bold)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('截止 ' + dueText(task.dueAt)).fontSize(13).fontColor(MUTED)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text('›').fontSize(24).fontColor(MUTED)
    }
    .width('100%')
    .padding(13)
    .backgroundColor(CARD)
    .borderRadius(17)
    .border({ width: 1, color: LINE })
    .id('task_' + task.id)
    .accessibilityGroup(true)
    .onClick(() => this.paths.pushPath({ name: 'Detail', param: task.id }))
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 14 }) {
          Row({ space: 8 }) {
            Column({ space: 3 }) {
              Text('作业与截止日期').fontSize(13).fontWeight(FontWeight.Medium).fontColor(MUTED)
              Text('课业清单').fontSize(33).fontWeight(FontWeight.Bold).fontColor(INK)
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            Button('＋ 新建')
              .fontSize(15).fontWeight(FontWeight.Bold).fontColor(FOREST).backgroundColor(LIME)
              .height(45)
              .enabled(!this.vm.loading && !this.vm.loadError)
              .id('newTask')
              .onClick(() => this.paths.pushPath({ name: 'Editor', param: 0 }))
          }.width('100%')
          if (!this.vm.loading && !this.vm.loadError) {
            this.progressCard(summarize(this.vm.tasks, this.vm.now))
            Row() {
              Text('作业列表').fontSize(21).fontWeight(FontWeight.Bold).fontColor(INK).layoutWeight(1)
              Text(this.visibleTasks().length + ' 项').fontSize(13).fontColor(MUTED)
            }.width('100%').padding({ top: 6 })
            TextInput({ placeholder: '搜索作业或课程', text: this.query })
              .fontSize(14).fontColor(INK).placeholderColor(MUTED).height(42)
              .cancelButton({ style: CancelButtonStyle.INPUT })
              .backgroundColor(CARD).border({ width: 1, color: LINE }).borderRadius(12)
              .id('searchTasks')
              .onChange((value: string) => this.query = value)
            Row({ space: 5 }) {
              ForEach(FILTERS, (item: TaskFilter) => {
                Button(item)
                  .type(ButtonType.Normal).borderRadius(10)
                  .fontSize(13).fontWeight(FontWeight.Medium)
                  .fontColor(this.filter === item ? '#FFFFFF' : FOREST)
                  .backgroundColor(this.filter === item ? FOREST : MINT)
                  .padding(0).height(41).layoutWeight(1)
                  .id('filter_' + item)
                  .accessibilityDescription(this.filter === item ? '已选中' : '')
                  .onClick(() => this.filter = item)
              })
            }.width('100%')
            if (this.visibleTasks().length === 0) {
              EmptyCard({
                title: this.vm.tasks.length === 0 ? '还没有作业' : '没有匹配的作业',
                message: this.vm.tasks.length === 0 ? '点「新建」记录第一项作业。' : '可切换筛选条件或调整关键词。'
              })
            } else {
              ForEach(this.visibleTasks(), (task: Task) => {
                this.taskCard(task)
              }, (task: Task) => task.id + '-' + task.updatedAt)
            }
          } else if (this.vm.loading) {
            EmptyCard({ title: '正在读取作业', message: '请稍候。' })
          } else {
            EmptyCard({ title: '读取失败', message: this.vm.loadError })
            Button('重试').height(46).backgroundColor(FOREST).onClick(() => this.retry())
          }
        }
        .width('100%').constraintSize({ maxWidth: 600 })
        .padding({ left: 20, right: 20, top: 18, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }.width('100%').height('100%').scrollBar(BarState.Off).align(Alignment.Top)
    }.width('100%').height('100%').backgroundColor(PAPER)
  }
}
