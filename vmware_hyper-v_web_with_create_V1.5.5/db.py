import pymysql

def get_db_connection():
    return pymysql.connect(
        host="localhost",
        user="root",
        password="Happy@year@123",
        database="vcenter_inventory",
        cursorclass=pymysql.cursors.DictCursor
    )
