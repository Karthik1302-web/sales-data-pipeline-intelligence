import pandas as pd
from logger import get_logger

logger = get_logger()

def load_data(file):
    try:
        logger.info('Loading csv Data..........')
        data = pd.read_csv(file, encoding='latin-1')
        logger.info('Data loaded successfully')
        return data
    except Exception as e:
        logger.exception(f'Cannot read the file : {e}')
        return None
    

        
        
    