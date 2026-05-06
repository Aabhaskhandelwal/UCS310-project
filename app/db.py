"""
Database connection helper for Flight Management System.
Uses mysql-connector-python to connect to MySQL.
"""

import mysql.connector
from mysql.connector import Error
import os
from dotenv import load_dotenv

load_dotenv()

def get_connection():
    """Create and return a MySQL database connection."""
    try:
        connection = mysql.connector.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            port=int(os.getenv('DB_PORT', 3306)),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', ''),
            database=os.getenv('DB_NAME', 'flight_management'),
            ssl_disabled=True
        )
        return connection
    except Error as e:
        print(f"Error connecting to database: {e}")
        return None


def execute_query(query, params=None, fetch=True):
    """Execute a SQL query and return results."""
    conn = get_connection()
    if conn is None:
        return None

    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(query, params or ())

        if fetch:
            result = cursor.fetchall()
            return result
        else:
            conn.commit()
            return cursor.rowcount
    except Error as e:
        print(f"Query error: {e}")
        conn.rollback()
        return None
    finally:
        if conn.is_connected():
            cursor.close()
            conn.close()


def call_procedure(proc_name, args):
    """Call a stored procedure and return the output params."""
    conn = get_connection()
    if conn is None:
        return None

    try:
        cursor = conn.cursor()
        result_args = cursor.callproc(proc_name, args)
        conn.commit()

        # try to fetch any result sets
        results = []
        for result in cursor.stored_results():
            results.extend(result.fetchall())

        return result_args, results
    except Error as e:
        print(f"Procedure error: {e}")
        conn.rollback()
        return None, []
    finally:
        if conn.is_connected():
            cursor.close()
            conn.close()
