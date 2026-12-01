import { common, Want } from '@kit.AbilityKit';
import { notificationManager } from '@kit.NotificationKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Task, dueText } from '../model/Task';

export enum ReminderResult {
  Sent,
  Disabled,
  Failed
}

export class ReminderService {
  async send(context: common.UIAbilityContext, task: Task): Promise<ReminderResult> {
    try {
      if (!(await notificationManager.isNotificationEnabled())) {
        try {
          await notificationManager.requestEnableNotification(context);
        } catch (error) {
          hilog.info(0x1234, 'CourseList', '通知授权请求未完成 %{public}d', error.code ?? -1);
        }
        if (!(await notificationManager.isNotificationEnabled())) {
          return ReminderResult.Disabled;
        }
      }
      const request: notificationManager.NotificationRequest = {
        id: task.id,
        notificationSlotType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: '作业提醒｜' + task.title,
            text: task.course + ' · 截止 ' + dueText(task.dueAt)
          }
        }
      };
      await notificationManager.publish(request);
      return ReminderResult.Sent;
    } catch (error) {
      hilog.error(0x1234, 'CourseList', '通知发送失败 %{public}d', error.code ?? -1);
      return ReminderResult.Failed;
    }
  }

  async openSettings(context: common.UIAbilityContext): Promise<boolean> {
    const want: Want = {
      bundleName: 'com.huawei.hmos.settings',
      abilityName: 'com.huawei.hmos.settings.MainAbility',
      uri: 'application_info_entry',
      parameters: { pushParams: context.abilityInfo.bundleName }
    };
    try {
      await context.startAbility(want);
      return true;
    } catch (error) {
      hilog.info(0x1234, 'CourseList', '无法打开系统设置 %{public}d', error.code ?? -1);
      return false;
    }
  }
}
