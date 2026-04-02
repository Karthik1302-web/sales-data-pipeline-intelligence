import pandas as pd
from logger import get_logger
import os
from sqlalchemy import create_engine
from urllib.parse import quote_plus
from dotenv import load_dotenv

load_dotenv()

logger = get_logger()

def get_connection():
    try:
        logger.info('Connecting to database')

        password = os.getenv('DB_PASSWORD')
        db_user = os.getenv('DB_USER')
        db_host = os.getenv('DB_HOST', 'localhost')
        db_name = os.getenv('DB_NAME')

        if not all([password, db_user, db_name]):
            raise Exception("Missing DB credentials")

        db_password = quote_plus(password)

        engine = create_engine(
            f'mysql+pymysql://{db_user}:{db_password}@{db_host}/{db_name}'
        )

        logger.info('Database connection successful')
        return engine

    except Exception as e:
        logger.exception(f'Database connection failed: {e}')
        raise