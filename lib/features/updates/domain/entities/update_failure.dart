/// Categorized failures for optional update checks, downloads, and installs.
enum UpdateFailureType {
  network,
  server,
  invalidResponse,
  noCompatibleAsset,
  downloadCancelled,
  downloadFailed,
  installFailed,
}

/// Typed domain failure carrying a localized Arabic message for the UI.
class UpdateFailure {
  const UpdateFailure({required this.type, required this.message});

  final UpdateFailureType type;
  final String message;

  static const UpdateFailure network = UpdateFailure(
    type: UpdateFailureType.network,
    message: 'تعذر الاتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مجدداً.',
  );

  static const UpdateFailure server = UpdateFailure(
    type: UpdateFailureType.server,
    message: 'تعذر الوصول إلى خادم التحديثات حالياً. يرجى المحاولة لاحقاً.',
  );

  static const UpdateFailure invalidResponse = UpdateFailure(
    type: UpdateFailureType.invalidResponse,
    message: 'تعذر قراءة بيانات الإصدار الجديد.',
  );

  static const UpdateFailure noCompatibleAsset = UpdateFailure(
    type: UpdateFailureType.noCompatibleAsset,
    message: 'لا يوجد ملف تثبيت APK متوافق مع جهازك في هذا الإصدار.',
  );

  static const UpdateFailure downloadCancelled = UpdateFailure(
    type: UpdateFailureType.downloadCancelled,
    message: 'تم إلغاء تحميل التحديث.',
  );

  static const UpdateFailure downloadFailed = UpdateFailure(
    type: UpdateFailureType.downloadFailed,
    message: 'تعذر تحميل ملف التحديث. يرجى المحاولة مرة أخرى.',
  );

  static const UpdateFailure installFailed = UpdateFailure(
    type: UpdateFailureType.installFailed,
    message: 'تعذر فتح مثبّت التحديث. تأكد من السماح بتثبيت التطبيقات.',
  );
}

/// Lightweight sealed result type returned by updater repository methods.
sealed class UpdateResult<T> {
  const UpdateResult();
}

final class UpdateSuccess<T> extends UpdateResult<T> {
  const UpdateSuccess(this.data);

  final T data;
}

final class UpdateError<T> extends UpdateResult<T> {
  const UpdateError(this.failure);

  final UpdateFailure failure;
}
