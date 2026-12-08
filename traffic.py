import logging
import os

import psycopg

logger = logging.getLogger(__name__)


def record_submission(address: str) -> None:
    host = os.getenv("TRAFFIC_DB_HOST")
    if not host:
        return

    try:
        with psycopg.connect(
            host=host, dbname="traffic", user="traffic_writer",
            password=os.environ["TRAFFIC_WRITER_PASSWORD"], connect_timeout=2,
            options="-c statement_timeout=1000",
        ) as connection:
            connection.execute(
                "SELECT reporting.record_submission(%s)",
                (None if address == "unknown" else address,),
            )
    except psycopg.Error as error:
        logger.warning("Traffic recording failed (%s)", type(error).__name__)
