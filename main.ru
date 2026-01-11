import requests
from aiogram import Bot, Dispatcher, types
from aiogram.utils import executor
import os

# Токен будет браться из переменной окружения Railway
TOKEN = os.environ.get("BOT_TOKEN")
bot = Bot(token=TOKEN)
dp = Dispatcher(bot)

MAX_PAGES = 5  # сколько страниц проверяем

@dp.message_handler(commands=['start'])
async def start(message: types.Message):
    await message.reply(
        "Привет! Я могу проверить позицию товара на Wildberries.\n"
        "Используй команду:\n"
        "/check <артикул> <поисковый запрос>\n"
        "Пример: /check 12345678 кроссовки мужские"
    )

@dp.message_handler(commands=['check'])
async def check_position(message: types.Message):
    try:
        parts = message.text.split(maxsplit=2)
        if len(parts) < 3:
            await message.reply("Используй команду так:\n/check <артикул> <поисковый запрос>")
            return

        article = parts[1]
        query = parts[2]

        found = False
        position = 0

        for page in range(1, MAX_PAGES + 1):
            url = f"https://search.wb.ru/exactmatch/ru/common/v4/search?query={query}&page={page}"
            resp = requests.get(url)
            data = resp.json()

            products = data.get("data", {}).get("products", [])
            for idx, product in enumerate(products):
                position += 1
                if str(product.get("id")) == article:
                    await message.reply(f"Товар {article} найден!\n"
                                        f"Запрос: {query}\n"
                                        f"Позиция: {position}\n"
                                        f"Страница: {page}")
                    found = True
                    break
            if found:
                break

        if not found:
            await message.reply(f"Товар {article} не найден в топ-{MAX_PAGES*50} по запросу '{query}'")

    except Exception as e:
        await message.reply(f"Ошибка: {e}")

if name == 'main':
    executor.start_polling(dp, skip_updates=True)