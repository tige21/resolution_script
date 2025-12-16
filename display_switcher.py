import ctypes
from ctypes import wintypes
from pynput import keyboard
import time
import threading

current_resolution = "3440x1440"
last_hotkey_time = 0
hotkey_lock = threading.Lock()

# Переменные для отслеживания последовательности клавиш
key_sequence = []
last_key_time = 0
SEQUENCE_TIMEOUT = 2.0  # Секунды между нажатиями

user32 = ctypes.windll.user32

class DEVMODE(ctypes.Structure):
    _fields_ = [
        ("dmDeviceName", ctypes.c_wchar * 32),
        ("dmSpecVersion", wintypes.WORD),
        ("dmDriverVersion", wintypes.WORD),
        ("dmSize", wintypes.WORD),
        ("dmDriverExtra", wintypes.WORD),
        ("dmFields", wintypes.DWORD),
        ("dmOrientation", ctypes.c_short),
        ("dmPaperSize", ctypes.c_short),
        ("dmPaperLength", ctypes.c_short),
        ("dmPaperWidth", ctypes.c_short),
        ("dmScale", ctypes.c_short),
        ("dmCopies", ctypes.c_short),
        ("dmDefaultSource", ctypes.c_short),
        ("dmPrintQuality", ctypes.c_short),
        ("dmColor", ctypes.c_short),
        ("dmDuplex", ctypes.c_short),
        ("dmYResolution", ctypes.c_short),
        ("dmTTOption", ctypes.c_short),
        ("dmCollate", ctypes.c_short),
        ("dmFormName", ctypes.c_wchar * 32),
        ("dmLogPixels", wintypes.WORD),
        ("dmBitsPerPel", wintypes.DWORD),
        ("dmPelsWidth", wintypes.DWORD),
        ("dmPelsHeight", wintypes.DWORD),
        ("dmDisplayFlags", wintypes.DWORD),
        ("dmDisplayFrequency", wintypes.DWORD),
        ("dmICMMethod", wintypes.DWORD),
        ("dmICMIntent", wintypes.DWORD),
        ("dmMediaType", wintypes.DWORD),
        ("dmDitherType", wintypes.DWORD),
        ("dmReserved1", wintypes.DWORD),
        ("dmReserved2", wintypes.DWORD),
        ("dmPanningWidth", wintypes.DWORD),
        ("dmPanningHeight", wintypes.DWORD),
    ]

ENUM_CURRENT_SETTINGS = -1
ENUM_REGISTRY_SETTINGS = -2
CDS_UPDATEREGISTRY = 0x00000001
CDS_TEST = 0x00000002
DISP_CHANGE_SUCCESSFUL = 0
DISP_CHANGE_RESTART = 1

def change_display_settings(width, height, frequency):
    dm = DEVMODE()
    dm.dmSize = ctypes.sizeof(DEVMODE)
    dm.dmFields = 0x00080000 | 0x00100000 | 0x00400000
    dm.dmPelsWidth = width
    dm.dmPelsHeight = height
    dm.dmDisplayFrequency = frequency

    result = user32.ChangeDisplaySettingsW(ctypes.byref(dm), 0)
    return result == DISP_CHANGE_SUCCESSFUL

def switch_to_1080p_144hz():
    global current_resolution
    success = change_display_settings(1920, 1080, 144)
    if success:
        current_resolution = "1920x1080"
        print("Разрешение изменено на 1920x1080 @ 144 Hz")
    else:
        print("Ошибка при изменении разрешения")

def switch_to_3440x1440():
    global current_resolution
    success = change_display_settings(3440, 1440, 144)
    if success:
        current_resolution = "3440x1440"
        print("Разрешение изменено на 3440x1440 @ 144 Hz")
    else:
        print("Ошибка при изменении разрешения")

def on_hotkey():
    """Обработчик горячей клавиши с защитой от двойного нажатия"""
    global current_resolution, last_hotkey_time

    with hotkey_lock:
        current_time = time.time()

        # Защита от случайного двойного срабатывания
        if current_time - last_hotkey_time < 1.0:
            return

        last_hotkey_time = current_time

        print(f"\n[{time.strftime('%H:%M:%S')}] Горячая клавиша нажата!")
        print(f"Текущее разрешение: {current_resolution}")

        if current_resolution == "3440x1440":
            switch_to_1080p_144hz()
        else:
            switch_to_3440x1440()

def on_press(key):
    """Обработчик нажатия клавиш"""
    global key_sequence, last_key_time

    try:
        current_time = time.time()

        # Сбрасываем последовательность если прошло много времени
        if current_time - last_key_time > SEQUENCE_TIMEOUT:
            key_sequence = []

        last_key_time = current_time

        # Проверяем если это цифровая клавиша
        if hasattr(key, 'char') and key.char is not None:
            # Добавляем клавишу в последовательность
            key_sequence.append(key.char)

            # Ограничиваем длину последовательности последними 3 символами
            if len(key_sequence) > 3:
                key_sequence = key_sequence[-3:]

            # Проверяем последовательность 789
            if key_sequence == ['7', '8', '9']:
                on_hotkey()
                key_sequence = []  # Сбрасываем после срабатывания

    except AttributeError:
        pass

def on_release(key):
    """Обработчик отпускания клавиш"""
    # Выход по Esc (опционально)
    if key == keyboard.Key.esc:
        return False

if __name__ == "__main__":
    import sys

    is_admin = ctypes.windll.shell32.IsUserAnAdmin()
    if not is_admin:
        print("ВНИМАНИЕ: Скрипт запущен БЕЗ прав администратора!")
        print("Для корректной работы рекомендуется запустить с правами администратора.")
        print("Продолжаю работу...\n")

    print("=" * 60)
    print("Display Switcher - Переключатель разрешений")
    print("=" * 60)
    print("Текущее разрешение: 3440x1440 @ 144 Hz")
    print("\nГорячая клавиша: 789 (набрать подряд цифры 7, 8, 9)")
    print("Переключение: 3440x1440 @ 144 Hz <-> 1920x1080 @ 144 Hz")
    print("\nСкрипт работает ГЛОБАЛЬНО - в любом окне и приложении!")
    print("Для выхода нажмите Esc в окне PowerShell")
    print("=" * 60)
    print("\n[OK] Скрипт готов к работе!")
    print("Нажмите 789 для переключения разрешения...\n")

    # Создаем слушатель клавиатуры
    with keyboard.Listener(on_press=on_press, on_release=on_release) as listener:
        try:
            listener.join()
        except KeyboardInterrupt:
            print("\n\n" + "=" * 60)
            print("Скрипт остановлен пользователем")
            print("=" * 60)
