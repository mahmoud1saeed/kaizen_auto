/// Supported modal flows for 4-digit PIN entry.
enum PinFlowMode { enable, disable, change }

String pinFlowTitle(PinFlowMode mode, int step) => switch ((mode, step)) {
  (PinFlowMode.enable, 0) => 'إنشاء رمز PIN',
  (PinFlowMode.enable, _) => 'تأكيد رمز PIN',
  (PinFlowMode.disable, _) => 'تعطيل قفل التطبيق',
  (PinFlowMode.change, 0) => 'تغيير رمز الـ PIN',
  (PinFlowMode.change, 1) => 'رمز PIN الجديد',
  _ => 'تأكيد الرمز الجديد',
};

String pinFlowSubtitle(PinFlowMode mode, int step) => switch ((mode, step)) {
  (PinFlowMode.enable, 0) => 'أدخل رمزاً مكوناً من 4 أرقام لحماية بيانات المحل',
  (PinFlowMode.enable, _) => 'أعد إدخال نفس الرمز للتأكيد',
  (PinFlowMode.disable, _) => 'أدخل رمز PIN الحالي لإيقاف القفل',
  (PinFlowMode.change, 0) => 'أدخل رمز PIN الحالي أولاً',
  (PinFlowMode.change, 1) => 'أدخل الرمز الجديد المكون من 4 أرقام',
  _ => 'أعد إدخال الرمز الجديد للتأكيد',
};
