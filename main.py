import pandas as pd
from logger import get_logger
from connect_db import get_connection
from extract_csv_data import load_data

logger = get_logger()

def main():
    logger.info('Pipeline started.....')
    
    #Connecting to database
    engine = get_connection()
    if engine is None:
        logger.error('Failed to connect to the database. Exiting pipeline.')
        return
    
    #Extracting csv data 
    sales_df = load_data(r'C:\TFOD\Projects\Data modelling Analysis\Sales.csv')
    if sales_df is None:
        logger.error('Failed to load data. Exiting pipeline.')
        return
    
    #Loading data to database
    sales_df.to_sql('sales',engine,if_exists='replace',index=False)
    
    logger.info('pipeline Completed')
    
    
if __name__ == '__main__':
    main()