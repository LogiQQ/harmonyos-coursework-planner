import { CourseStats, summarizeCourses } from '../model/Task';
import { TaskViewModel } from '../viewmodel/TaskViewModel';
import { AMBER, CARD, FOREST, GOLD, INK, LIME, LINE, MINT, MUTED, PAPER, RED, ROSE } from '../components/Palette';
import { EmptyCard, PageBar } from '../components/PlannerComponents';

interface MetricOptions {
  label: string;
  value: number;
  foreground: string;
  background: string;
}

@ComponentV2
export struct TaskStatistics {
  @Require @Param vm: TaskViewModel;
  @Require @Param paths: NavPathStack;

  @Builder
  metric($$: MetricOptions) {
    Column({ space: 4 }) {
      Text($$.value.toString()).fontSize(25).fontWeight(FontWeight.Bold).fontColor($$.foreground)
      Text($$.label).fontSize(13).fontColor($$.foreground)
    }
    .layoutWeight(1).alignItems(HorizontalAlign.Start).padding(12).backgroundColor($$.background).borderRadius(13)
  }

  @Builder
  overview() {
    Column({ space: 14 }) {
      Row() {
        Column({ space: 9 }) {
          Text('总完成率').fontColor(LIME).fontSize(14).fontWeight(FontWeight.Bold)
          Text(this.vm.stats.done + ' / ' + this.vm.stats.total + ' 项已完成').fontSize(20).fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Text(this.vm.stats.percent + '%').fontSize(34).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
          .id('statsPercent')
      }.width('100%')
      Progress({ value: this.vm.stats.percent, total: 100, type: ProgressType.Linear })
        .color(LIME).backgroundColor('#4C6A5C').style({ strokeWidth: 8 }).width('100%')
    }.width('100%').padding(18).backgroundColor(FOREST).borderRadius(22)
    Row({ space: 6 }) {
      this.metric({ label: '待完成', value: this.vm.stats.pending, foreground: AMBER, background: GOLD })
      this.metric({ label: '已逾期', value: this.vm.stats.overdue, foreground: RED, background: ROSE })
      this.metric({ label: '已完成', value: this.vm.stats.done, foreground: FOREST, background: MINT })
    }.width('100%')
  }

  @Builder
  courseRow(course: CourseStats) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(course.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor(INK)
          .layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(course.done + ' / ' + course.total).fontSize(14).fontColor(MUTED)
      }.width('100%')
      Progress({ value: course.done, total: course.total, type: ProgressType.Linear })
        .width('100%').color(FOREST).backgroundColor(MINT).style({ strokeWidth: 6 })
    }
    .width('100%').padding(14).backgroundColor(CARD).borderRadius(14).border({ width: 1, color: LINE })
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        PageBar({ title: '进度统计', back: () => { this.paths.pop(); } })
        Scroll() {
          Column({ space: 13 }) {
            this.overview()
            Text('按课程查看').fontSize(20).fontWeight(FontWeight.Bold).fontColor(INK).padding({ top: 5 })
            if (this.vm.tasks.length === 0) {
              EmptyCard({ title: '暂无统计', message: '添加作业后即可查看各课程的进度。' })
            } else {
              ForEach(summarizeCourses(this.vm.tasks), (course: CourseStats) => {
                this.courseRow(course)
              }, (course: CourseStats) => course.name + '-' + course.done + '-' + course.total)
            }
          }.width('100%').alignItems(HorizontalAlign.Start).padding({ bottom: 15 })
        }.width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
      }
      .width('100%').height('100%').constraintSize({ maxWidth: 600 })
      .padding({ left: 20, right: 20, top: 14 })
    }
    .backgroundColor(PAPER)
    .hideTitleBar(true)
  }
}
