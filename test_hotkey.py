import keyboard
import time

verbose_mode = True  # Всегда включен для теста

print("=" * 60)
print("Тест горячих клавиш с логированием")
print("=" * 60)

def test_hotkey():
    print(f"\n{'=' * 60}")
    print(f"[{time.strftime('%H:%M:%S')}] ГОРЯЧАЯ КЛАВИША СРАБОТАЛА!")
    print("Тест успешен!")
    print("=" * 60)

def toggle_verbose():
    """Переключение режима подробного логирования по F12"""
    global verbose_mode
    verbose_mode = not verbose_mode
    status = "ВКЛЮЧЕН" if verbose_mode else "ВЫКЛЮЧЕН"
    print(f"\n[F12] Режим подробного логирования: {status}")

def log_key_press(event):
    """Событийное логирование нажатий клавиш"""
    global verbose_mode

    key_name = event.name

    # Важные клавиши
    important_keys = {
        'ctrl', 'alt', 'shift', 'win', 'alt gr',
        'home', 'end', 'page up', 'page down',
        'insert', 'delete', 'esc',
        'f1', 'f2', 'f3', 'f4', 'f5', 'f6',
        'f7', 'f8', 'f9', 'f10', 'f11', 'f12'
    }

    # В обычном режиме - только важные клавиши
    if not verbose_mode:
        if key_name.lower() not in important_keys:
            return

    # Получаем состояние модификаторов
    modifiers = []
    if keyboard.is_pressed('ctrl'):
        modifiers.append('Ctrl')
    if keyboard.is_pressed('alt'):
        modifiers.append('Alt')
    if keyboard.is_pressed('shift'):
        modifiers.append('Shift')

    # Форматируем вывод
    mod_str = '+'.join(modifiers)
    if mod_str and key_name.lower() not in ['ctrl', 'alt', 'shift']:
        output = f"[KEY] {mod_str}+{key_name}"
    else:
        output = f"[KEY] {key_name}"

    # Выводим (не фильтруем F12 в тестовом режиме)
    print(output)

# Пробуем разные варианты комбинации клавиш
hotkey_variants = [
    'ctrl+alt+home',
    'ctrl+alt gr+home',
    'left ctrl+left alt+home',
    'right ctrl+right alt+home'
]

registered = False
for variant in hotkey_variants:
    try:
        keyboard.add_hotkey(variant, test_hotkey, suppress=False)
        print(f"[OK] Зарегистрирована комбинация: {variant}")
        registered = True
    except Exception as e:
        print(f"[FAIL] Не удалось зарегистрировать {variant}: {e}")

if not registered:
    print("\n[ERROR] Не удалось зарегистрировать ни одну комбинацию!")
else:
    # Регистрируем событийное логирование нажатий клавиш
    keyboard.on_press(log_key_press)
    print("[OK] Логирование клавиш включено (все клавиши будут отображаться)")

    # Регистрируем F12 для переключения verbose режима
    try:
        keyboard.add_hotkey('f12', toggle_verbose, suppress=False)
        print("[OK] F12 - переключение режима логирования")
    except Exception as e:
        print(f"[WARN] Не удалось зарегистрировать F12: {e}")

    print("\n[OK] Тест готов!")
    print("Нажмите Ctrl + Alt + Home для проверки")
    print("Нажмите F12 для переключения подробного логирования")
    print("Нажмите Ctrl + C для выхода\n")

    try:
        keyboard.wait()
    except KeyboardInterrupt:
        print("\nТест завершён")
