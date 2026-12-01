import { common } from '@kit.AbilityKit';
import { PAPER } from '../components/Palette';
import { TaskViewModel } from '../viewmodel/TaskViewModel';
import { Dashboard } from './Dashboard';
import { TaskDetail } from './TaskDetail';
import { TaskEditor } from './TaskEditor';
import { TaskStatistics } from './TaskStatistics';

@Entry
@ComponentV2
struct Index {
  @Local private vm: TaskViewModel = new TaskViewModel();
  private paths: NavPathStack = new NavPathStack();
  private clock: number = -1;

  aboutToAppear(): void {
    this.reload();
    this.clock = setInterval(() => this.vm.tick(), 15000);
  }

  onPageShow(): void {
    this.vm.tick();
  }

  aboutToDisappear(): void {
    clearInterval(this.clock);
  }

  private reload(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.vm.load(context);
  }

  @Builder
  destination(name: string, param: Object) {
    if (name === 'Detail') {
      TaskDetail({ vm: this.vm, paths: this.paths, taskId: param as number })
    } else if (name === 'Editor') {
      TaskEditor({ vm: this.vm, paths: this.paths, taskId: param as number })
    } else if (name === 'Stats') {
      TaskStatistics({ vm: this.vm, paths: this.paths })
    }
  }

  build() {
    Navigation(this.paths) {
      Dashboard({ vm: this.vm, paths: this.paths, retry: () => this.reload() })
    }
    .navDestination(this.destination)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .backgroundColor(PAPER)
    .width('100%')
    .height('100%')
  }
}
