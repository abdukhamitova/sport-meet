class Validators {
  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите email';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(v.trim())) {
      return 'Неверный формат email';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Введите пароль';
    if (v.length < 4) return 'Минимум 6 символов';
    return null;
  }

  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите имя';
    if (v.trim().length < 2) return 'Минимум 2 символа';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Подтвердите пароль';
    if (v != original) return 'Пароли не совпадают';
    return null;
  }
}
