"""
Flight Management System - Streamlit operations interface.
The UI is intentionally thin: it presents data and calls SQL procedures.
"""

import os
import sys
from datetime import date

import pandas as pd
import streamlit as st

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from app.queries import (
    get_all_aircraft,
    get_all_airports,
    get_all_countries,
    get_all_employees,
    get_all_flights,
    get_all_passengers,
    get_all_routes,
    get_all_transactions,
    get_available_flights,
    get_booking_log,
    get_daily_revenue,
    get_dashboard_metrics,
    get_fares_for_flight,
    get_revenue_by_class,
    get_route_utilization,
)
from app.services import (
    add_employee,
    add_passenger,
    book_ticket,
    cancel_booking,
    latest_allowed_dob,
)

st.set_page_config(
    page_title="FlightOps DBMS",
    page_icon="FL",
    layout="wide",
    initial_sidebar_state="expanded",
)


st.markdown(
    """
<style>
:root {
    --bg: #080b12;
    --bg-soft: #0d121c;
    --sidebar: #0a0f18;
    --panel: #111827;
    --panel-2: #151f2e;
    --line: #263244;
    --ink: #f3f7fb;
    --muted: #9aa8b7;
    --teal: #45d0c4;
    --amber: #f0b84f;
    --plum: #ef7da2;
    --danger: #ff6b6b;
}

html, body, [class*="css"] {
    font-family: "Segoe UI", Arial, sans-serif !important;
    color: var(--ink) !important;
    background: var(--bg) !important;
}

#MainMenu, footer, header { visibility: hidden; }

.stApp,
[data-testid="stAppViewContainer"],
[data-testid="stHeader"],
.main,
div[data-testid="stVerticalBlock"] {
    background: var(--bg) !important;
    color: var(--ink) !important;
}

.block-container {
    padding-top: 1.4rem !important;
    padding-bottom: 2rem !important;
    max-width: 1480px !important;
    background: var(--bg) !important;
}

section[data-testid="stSidebar"] {
    background: var(--sidebar) !important;
    border-right: 1px solid var(--line) !important;
}

section[data-testid="stSidebar"] * {
    color: var(--ink) !important;
}

section[data-testid="stSidebar"] [data-testid="stMarkdownContainer"] p,
section[data-testid="stSidebar"] [data-testid="stCaptionContainer"] {
    color: var(--muted) !important;
}

section[data-testid="stSidebar"] label,
section[data-testid="stSidebar"] [role="radiogroup"] label {
    color: var(--muted) !important;
}

section[data-testid="stSidebar"] [data-checked="true"] label,
section[data-testid="stSidebar"] input:checked + div {
    color: var(--teal) !important;
}

.brand {
    padding: 1.1rem 0.5rem 0.8rem 0.5rem;
    border-bottom: 1px solid var(--line);
    margin-bottom: 0.75rem;
}
.brand-title {
    font-size: 1.25rem;
    font-weight: 750;
    letter-spacing: 0.02em;
    color: var(--ink);
}
.brand-subtitle {
    color: var(--muted);
    font-size: 0.78rem;
    margin-top: 0.2rem;
}

.page-kicker {
    color: var(--teal);
    font-size: 0.72rem;
    letter-spacing: 0.16em;
    text-transform: uppercase;
    font-weight: 700;
    margin-bottom: 0.15rem;
}
.page-title {
    font-size: 2rem;
    font-weight: 760;
    margin: 0 0 0.25rem 0;
    color: var(--ink);
}
.page-copy {
    color: var(--muted);
    font-size: 0.92rem;
    max-width: 880px;
    margin-bottom: 1.1rem;
}
.section-title {
    color: var(--ink);
    font-size: 1.05rem;
    font-weight: 720;
    margin-top: 0.5rem;
    margin-bottom: 0.35rem;
}
.section-note {
    color: var(--muted);
    font-size: 0.86rem;
    margin-bottom: 0.75rem;
}

[data-testid="stMetric"] {
    background: var(--panel);
    border: 1px solid var(--line);
    border-radius: 8px;
    padding: 0.95rem 1rem;
    box-shadow: 0 10px 24px rgba(0, 0, 0, 0.16);
}
[data-testid="stMetricLabel"] {
    color: var(--muted) !important;
}
[data-testid="stMetricValue"] {
    color: var(--ink) !important;
}

.status-pill {
    display: inline-block;
    padding: 0.18rem 0.55rem;
    border-radius: 999px;
    font-size: 0.72rem;
    font-weight: 700;
    border: 1px solid var(--line);
}
.pill-teal { color: var(--teal); background: #0b312f; }
.pill-amber { color: var(--amber); background: #33250d; }
.pill-plum { color: var(--plum); background: #341322; }

.stButton > button {
    border-radius: 7px !important;
    font-weight: 650 !important;
    background: var(--panel-2) !important;
    color: var(--ink) !important;
    border: 1px solid var(--line) !important;
}
.stButton > button:hover {
    border-color: var(--teal) !important;
    color: var(--teal) !important;
}
.stButton > button[kind="primary"] {
    background: var(--teal) !important;
    border-color: var(--teal) !important;
    color: #061014 !important;
}
.stDataFrame {
    border: 1px solid var(--line) !important;
    border-radius: 8px !important;
    background: var(--panel) !important;
}
div[data-testid="stExpander"] {
    border: 1px solid var(--line) !important;
    border-radius: 8px !important;
    background: var(--panel) !important;
}
div[data-testid="stExpander"] summary {
    color: var(--ink) !important;
}

[data-testid="stTabs"] [data-baseweb="tab-list"] {
    background: var(--bg) !important;
    border-bottom: 1px solid var(--line) !important;
}
[data-testid="stTabs"] [data-baseweb="tab"] {
    color: var(--muted) !important;
}
[data-testid="stTabs"] [aria-selected="true"] {
    color: var(--teal) !important;
}

.stTextInput input,
.stNumberInput input,
.stDateInput input,
.stTextArea textarea,
.stSelectbox [data-baseweb="select"],
.stMultiSelect [data-baseweb="select"] {
    background: var(--panel) !important;
    color: var(--ink) !important;
    border: 1px solid var(--line) !important;
    border-radius: 7px !important;
}

.stTextInput input::placeholder,
.stTextArea textarea::placeholder {
    color: #6f7f91 !important;
}

.stTextInput label,
.stNumberInput label,
.stDateInput label,
.stTextArea label,
.stSelectbox label,
.stMultiSelect label {
    color: var(--muted) !important;
}

[data-baseweb="popover"],
[data-baseweb="menu"],
[role="listbox"] {
    background: var(--panel-2) !important;
    color: var(--ink) !important;
}

[data-baseweb="option"] {
    background: var(--panel-2) !important;
    color: var(--ink) !important;
}

[data-baseweb="option"]:hover {
    background: #1e2b3e !important;
}

.stAlert {
    background: var(--panel) !important;
    color: var(--ink) !important;
    border: 1px solid var(--line) !important;
}

hr {
    border-color: var(--line) !important;
}

p, span, label, div {
    color: inherit;
}
</style>
""",
    unsafe_allow_html=True,
)


def money(value):
    try:
        return f"INR {float(value):,.0f}"
    except (TypeError, ValueError):
        return "INR 0"


def as_df(rows):
    return pd.DataFrame(rows or [])


def page_header(kicker, title, copy):
    st.markdown(f'<div class="page-kicker">{kicker}</div>', unsafe_allow_html=True)
    st.markdown(f'<h1 class="page-title">{title}</h1>', unsafe_allow_html=True)
    st.markdown(f'<div class="page-copy">{copy}</div>', unsafe_allow_html=True)


def section(title, note=None):
    st.markdown(f'<div class="section-title">{title}</div>', unsafe_allow_html=True)
    if note:
        st.markdown(f'<div class="section-note">{note}</div>', unsafe_allow_html=True)


def make_options(rows, label_func, value_key):
    return {label_func(row): row[value_key] for row in rows}


def passenger_form(form_key, countries):
    country_options = make_options(
        countries,
        lambda c: f"{c['country_name']} ({c['country_code']})",
        "country_id",
    )

    with st.form(form_key):
        col1, col2, col3 = st.columns(3)
        with col1:
            first_name = st.text_input("First name", key=f"{form_key}_first")
            last_name = st.text_input("Last name", key=f"{form_key}_last")
            gender = st.selectbox(
                "Gender", ["Male", "Female", "Other"], key=f"{form_key}_gender"
            )
        with col2:
            email = st.text_input("Email", key=f"{form_key}_email")
            phone = st.text_input("Contact number", key=f"{form_key}_phone")
            passport = st.text_input("Passport number", key=f"{form_key}_passport")
        with col3:
            max_dob = latest_allowed_dob()
            dob = st.date_input(
                "Date of birth",
                value=max_dob,
                min_value=date(1900, 1, 1),
                max_value=max_dob,
                key=f"{form_key}_dob",
            )
            if country_options:
                country_label = st.selectbox(
                    "Nationality",
                    list(country_options.keys()),
                    key=f"{form_key}_country",
                )
            else:
                country_label = None
                st.warning("Country master data is empty.")
            address = st.text_area("Address", height=78, key=f"{form_key}_address")

        submitted = st.form_submit_button("Register passenger", type="primary")

    if not submitted:
        return

    if not country_options:
        st.error("Load country seed data before registering passengers.")
        return

    if not first_name or not last_name or not passport:
        st.warning("First name, last name, and passport number are required.")
        return

    passenger_id = add_passenger(
        first_name,
        last_name,
        email,
        phone,
        passport,
        dob,
        country_options[country_label],
        address=address,
        gender=gender,
    )

    if passenger_id:
        st.success(f"Passenger registered. ID: {passenger_id}")
    else:
        st.error(
            "Passenger registration failed. Check duplicate passport, country data, or database constraints."
        )


with st.sidebar:
    st.markdown(
        """
        <div class="brand">
            <div class="brand-title">FlightOps DBMS</div>
            <div class="brand-subtitle">Airline operations database</div>
        </div>
        """,
        unsafe_allow_html=True,
    )
    page = st.radio(
        "Navigate",
        ["Overview", "Flights", "Bookings", "Passengers", "Admin"],
        label_visibility="collapsed",
    )
    st.caption("UCS310 DBMS project")
    st.caption("MySQL + Python + Streamlit")


# ──────────────────────────────────────────────────────────────────────────────
# OVERVIEW
# ──────────────────────────────────────────────────────────────────────────────
if page == "Overview":
    page_header(
        "Command center",
        "Flight Management System",
        "A normalized airline operations database for flights, aircraft, airports, passengers, bookings, fares, employees, payments, and reporting.",
    )

    metrics = get_dashboard_metrics()
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Flights", metrics.get("flights", 0))
    c2.metric("Passengers", metrics.get("passengers", 0))
    c3.metric("Confirmed bookings", metrics.get("confirmed_bookings", 0))
    c4.metric("Revenue", money(metrics.get("revenue", 0)))

    c5, c6, c7, c8 = st.columns(4)
    c5.metric("Employees", metrics.get("employees", 0))
    c6.metric("Transactions", metrics.get("bookings", 0))
    c7.metric("Avg occupancy", f"{metrics.get('avg_occupancy') or 0}%")
    c8.metric("Core tables", "9")

    left, right = st.columns([1.2, 1])
    with left:
        section(
            "Recent transactions", "Latest booking, payment, and cancellation records."
        )
        recent = as_df(get_all_transactions()).head(8)
        if recent.empty:
            st.info("No transactions available. Load seed data or create a booking.")
        else:
            st.dataframe(recent, use_container_width=True, hide_index=True)

        with st.expander("View SQL — transaction query"):
            st.code(
                """SELECT t.transaction_id, t.booking_date, t.transaction_type,
       CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
       f.flight_number,
       CONCAT(a1.city, ' -> ', a2.city) AS route,
       af.class_type, t.seat_number,
       t.booking_status, t.payment_status, t.payment_method, t.charge_amount
FROM Transactions t
JOIN Passengers p  ON t.passenger_id = p.passenger_id
JOIN Flight f      ON t.flight_id    = f.flight_id
JOIN Route r       ON f.route_id     = r.route_id
JOIN Airport a1    ON r.origin_airport_id      = a1.airport_id
JOIN Airport a2    ON r.destination_airport_id = a2.airport_id
JOIN AirFare af    ON t.fare_id      = af.fare_id
ORDER BY t.booking_date DESC""",
                language="sql",
            )

    with right:
        section(
            "Synopsis coverage",
            "DBMS components implemented per the project synopsis.",
        )
        coverage = pd.DataFrame(
            [
                {"Area": "Normalization", "Implementation": "3NF — 9 core tables"},
                {"Area": "Transactions", "Implementation": "book_ticket procedure with ROLLBACK path"},
                {"Area": "Triggers", "Implementation": "4 triggers: validation, seat mgmt, audit log"},
                {"Area": "Integrity", "Implementation": "PK, FK, UNIQUE, CHECK, ENUM constraints"},
                {"Area": "Procedures", "Implementation": "book_ticket, update_booking_status, cancel_flight"},
                {"Area": "Functions", "Implementation": "calculate_total_fare, flight_revenue, has_seat_available"},
            ]
        )
        st.dataframe(coverage, use_container_width=True, hide_index=True)

    st.markdown("---")
    section(
        "Trigger audit log (Booking_Log)",
        "Every INSERT/UPDATE on Transactions fires trg_after_transaction_insert or trg_after_transaction_update, which writes a row here. "
        "This table proves triggers are executing — it is never written by the application layer.",
    )
    log = as_df(get_booking_log()).head(12)
    if log.empty:
        st.info("No audit entries yet. Create or cancel a booking to see trigger activity.")
    else:
        st.dataframe(log, use_container_width=True, hide_index=True)

    with st.expander("View SQL — booking log query"):
        st.code(
            """SELECT bl.log_id, bl.transaction_id,
       bl.old_status, bl.new_status,
       bl.changed_at, bl.change_description
FROM Booking_Log bl
ORDER BY bl.changed_at DESC, bl.log_id DESC
LIMIT 100""",
            language="sql",
        )


# ──────────────────────────────────────────────────────────────────────────────
# FLIGHTS
# ──────────────────────────────────────────────────────────────────────────────
elif page == "Flights":
    page_header(
        "Flight management",
        "Schedule and capacity",
        "Review scheduled flights with route, aircraft, seat availability, and occupancy.",
    )

    flights = as_df(get_all_flights())
    if flights.empty:
        st.info("No flights found. Rebuild the database using the SQL setup scripts.")
    else:
        fc1, fc2, fc3 = st.columns(3)
        with fc1:
            status_values = sorted(flights["status"].dropna().unique())
            selected_status = st.multiselect(
                "Status", status_values, default=status_values
            )
        with fc2:
            origin_values = sorted(flights["origin"].dropna().unique())
            selected_origins = st.multiselect(
                "Origin", origin_values, default=origin_values
            )
        with fc3:
            selected_type = st.selectbox(
                "Route type", ["All"] + sorted(flights["route_type"].dropna().unique())
            )

        filtered = flights[
            flights["status"].isin(selected_status)
            & flights["origin"].isin(selected_origins)
        ]
        if selected_type != "All":
            filtered = filtered[filtered["route_type"] == selected_type]

        section("Flight schedule")
        st.dataframe(filtered, use_container_width=True, hide_index=True)

        with st.expander("View SQL — flight schedule query (5-table JOIN)"):
            st.code(
                """SELECT
    f.flight_id, f.flight_number, f.flight_date,
    a1.city AS origin,      a1.airport_code AS origin_code,
    a2.city AS destination, a2.airport_code AS destination_code,
    f.departure_time, f.arrival_time,
    r.route_type,
    at.model_name AS aircraft, at.seat_capacity,
    f.available_seats,
    at.seat_capacity - f.available_seats AS booked_seats,
    ROUND(((at.seat_capacity - f.available_seats) / at.seat_capacity) * 100, 2) AS occupancy_pct,
    f.status
FROM Flight f
JOIN Route r        ON f.route_id = r.route_id
JOIN Airport a1     ON r.origin_airport_id      = a1.airport_id
JOIN Airport a2     ON r.destination_airport_id = a2.airport_id
JOIN Airplane_Type at ON f.type_id = at.type_id
ORDER BY f.departure_time""",
                language="sql",
            )

        section("Fare lookup", "Select a flight to inspect class-wise fares.")
        flight_options = make_options(
            flights.to_dict("records"),
            lambda f: f"{f['flight_number']} | {f['origin_code']} to {f['destination_code']} | {f['flight_date']}",
            "flight_id",
        )
        selected = st.selectbox("Flight", list(flight_options.keys()))
        fares = as_df(get_fares_for_flight(flight_options[selected]))
        if fares.empty:
            st.warning("No fares defined for this flight.")
        else:
            st.dataframe(fares, use_container_width=True, hide_index=True)

        with st.expander("View SQL — fare query with tax calculation"):
            st.code(
                """SELECT fare_id, class_type, charge_amount, tax_percentage,
       ROUND(charge_amount + (charge_amount * tax_percentage / 100), 2) AS total_amount,
       description, currency
FROM AirFare
WHERE flight_id = %s
ORDER BY FIELD(class_type, 'Economy', 'Business', 'First')

-- The trigger trg_before_transaction_insert calls:
-- calculate_total_fare(fare_id) to auto-populate charge_amount on booking""",
                language="sql",
            )


# ──────────────────────────────────────────────────────────────────────────────
# BOOKINGS
# ──────────────────────────────────────────────────────────────────────────────
elif page == "Bookings":
    page_header(
        "Booking management",
        "Book tickets and verify payments",
        "Ticket booking calls the stored procedure book_ticket — validation, fare calculation, seat management, and rollback logic all execute inside MySQL, not Python.",
    )

    passengers = get_all_passengers()
    available = get_available_flights()

    tab_book, tab_register, tab_cancel = st.tabs(
        ["Book ticket", "Register passenger", "Cancel booking"]
    )

    with tab_book:
        st.info(
            "Booking calls `CALL book_ticket(passenger_id, flight_id, fare_id, seat_number, @txn_id, @msg)` inside a transaction block. "
            "On success: COMMIT. On any error (no seats, wrong fare, duplicate seat): ROLLBACK. "
            "Two triggers fire automatically: `trg_before_transaction_insert` (validation + fare calc) and `trg_after_transaction_insert` (seat decrement + audit log).",
            icon="ℹ️",
        )

        if not passengers:
            st.info("No passengers exist yet. Register a passenger first.")
        elif not available:
            st.info("No scheduled flights currently have seats available.")
        else:
            with st.form("booking_form"):
                b1, b2, b3 = st.columns([1.1, 1.3, 1])
                with b1:
                    passenger_options = make_options(
                        passengers,
                        lambda p: f"{p['full_name']} | {p['passport_number']}",
                        "passenger_id",
                    )
                    passenger_label = st.selectbox(
                        "Passenger", list(passenger_options.keys())
                    )
                with b2:
                    flight_options = make_options(
                        available,
                        lambda f: (
                            f"{f['flight_number']} | {f['origin_code']} to {f['destination_code']} "
                            f"| {f['departure_time']} | {f['available_seats']} seats"
                        ),
                        "flight_id",
                    )
                    flight_label = st.selectbox("Flight", list(flight_options.keys()))
                    flight_id = flight_options[flight_label]
                    fares = get_fares_for_flight(flight_id)
                    fare_options = make_options(
                        fares,
                        lambda f: f"{f['class_type']} | {money(f['total_amount'])}",
                        "fare_id",
                    )
                    if fare_options:
                        fare_label = st.selectbox(
                            "Fare class", list(fare_options.keys())
                        )
                    else:
                        fare_label = None
                        st.warning("No fares exist for this flight.")
                with b3:
                    seat_number = st.text_input("Seat number", placeholder="12A")
                    submitted = st.form_submit_button("Confirm booking", type="primary")

            if submitted:
                if not seat_number:
                    st.warning("Seat number is required.")
                elif not fare_options:
                    st.warning("No fare exists for the selected flight.")
                else:
                    transaction_id, message = book_ticket(
                        passenger_options[passenger_label],
                        flight_options[flight_label],
                        fare_options[fare_label],
                        seat_number.strip().upper(),
                    )
                    if transaction_id and transaction_id > 0:
                        st.success(
                            f"{message} — Stored procedure `book_ticket` executed with COMMIT. "
                            f"Transaction ID: **{transaction_id}**"
                        )
                        st.info(
                            "Triggers that fired automatically:\n"
                            "1. `trg_before_transaction_insert` — validated flight status, seat availability, fare ownership; auto-set charge_amount via `calculate_total_fare()`\n"
                            "2. `trg_after_transaction_insert` — decremented `Flight.available_seats`; inserted audit record into `Booking_Log`\n\n"
                            "Check the **Overview** page → Trigger audit log to see the Booking_Log entry."
                        )
                    else:
                        st.error(
                            f"{message} — Stored procedure `book_ticket` issued ROLLBACK. "
                            "No partial changes were committed to the database (Atomicity)."
                        )

        with st.expander("View SQL — stored procedure call"):
            st.code(
                """-- Python calls this via mysql.connector:
CALL book_ticket(
    p_passenger_id  => :passenger_id,
    p_flight_id     => :flight_id,
    p_fare_id       => :fare_id,
    p_seat_number   => :seat_number,
    p_transaction_id OUT,   -- returns new transaction ID
    p_message        OUT    -- returns status message
);

-- Inside the procedure (simplified):
START TRANSACTION;
  SELECT available_seats INTO v_seats
  FROM Flight WHERE flight_id = p_flight_id FOR UPDATE;  -- row lock

  INSERT INTO Transactions (passenger_id, flight_id, fare_id, seat_number,
      booking_status, payment_status, ...)
  VALUES (...);
  -- ^ This INSERT fires trg_before + trg_after automatically

  SET p_transaction_id = LAST_INSERT_ID();
  COMMIT;
-- On any SQLEXCEPTION: ROLLBACK; SET p_message = 'error...'""",
                language="sql",
            )

    with tab_register:
        countries = get_all_countries()
        passenger_form("booking_register", countries)

    with tab_cancel:
        section(
            "Cancel a confirmed booking",
            "Calls stored procedure update_booking_status — fires trg_after_transaction_update which releases the seat back to the flight pool, sets payment_status to Refunded, and writes an audit entry to Booking_Log.",
        )
        st.info(
            "This demonstrates: stored procedure call → trigger execution → seat count increment → audit log update — all as one atomic operation.",
            icon="ℹ️",
        )

        all_txns = as_df(get_all_transactions())
        confirmed_txns = (
            all_txns[all_txns["booking_status"] == "Confirmed"]
            if not all_txns.empty
            else pd.DataFrame()
        )

        if confirmed_txns.empty:
            st.info("No confirmed bookings to cancel. Create a booking first.")
        else:
            cancel_options = {
                f"TXN #{row['transaction_id']} | {row['passenger_name']} | {row['flight_number']} | {row['route']} | Seat {row['seat_number']}": row[
                    "transaction_id"
                ]
                for _, row in confirmed_txns.iterrows()
            }
            col_c1, col_c2 = st.columns([3, 1])
            with col_c1:
                cancel_label = st.selectbox(
                    "Select booking to cancel", list(cancel_options.keys())
                )
            with col_c2:
                st.markdown("<br>", unsafe_allow_html=True)
                do_cancel = st.button("Cancel booking", type="primary")

            if do_cancel:
                msg = cancel_booking(cancel_options[cancel_label])
                st.success(
                    f"{msg} — Procedure `update_booking_status` called with status='Cancelled'."
                )
                st.info(
                    "Trigger `trg_after_transaction_update` fired:\n"
                    "- `Flight.available_seats` incremented by 1 (seat returned to pool)\n"
                    "- `payment_status` set to 'Refunded'\n"
                    "- New row inserted into `Booking_Log` recording old_status → new_status\n\n"
                    "Verify on Overview → Trigger audit log."
                )

        with st.expander("View SQL — cancellation procedure call"):
            st.code(
                """CALL update_booking_status(
    p_transaction_id => :transaction_id,
    p_new_status     => 'Cancelled',
    p_message        OUT
);

-- Inside update_booking_status (key logic):
IF v_current_status = 'Cancelled' THEN
    SET p_message = 'Already cancelled'; LEAVE proc;
END IF;

UPDATE Transactions
SET booking_status = p_new_status,
    payment_status = CASE WHEN p_new_status = 'Cancelled' THEN 'Refunded'
                          ELSE payment_status END
WHERE transaction_id = p_transaction_id;
-- ^ UPDATE fires trg_after_transaction_update automatically""",
                language="sql",
            )


# ──────────────────────────────────────────────────────────────────────────────
# PASSENGERS
# ──────────────────────────────────────────────────────────────────────────────
elif page == "Passengers":
    page_header(
        "Passenger management",
        "Registry and nationality records",
        "Maintain passenger identity, contact, passport, age, and nationality data without exposing foreign-key IDs to users.",
    )

    countries = get_all_countries()
    passengers = as_df(get_all_passengers())

    with st.expander("Register new passenger", expanded=False):
        passenger_form("passenger_page_register", countries)

    section("Passenger registry")
    if passengers.empty:
        st.info("No passengers found.")
    else:
        pc1, pc2 = st.columns([1, 2])
        with pc1:
            nationality_values = ["All"] + sorted(
                passengers["nationality"].dropna().unique()
            )
            nationality = st.selectbox("Nationality", nationality_values)
        with pc2:
            search = st.text_input(
                "Search passenger", placeholder="Name, passport, email, or phone"
            )

        filtered = passengers.copy()
        if nationality != "All":
            filtered = filtered[filtered["nationality"] == nationality]
        if search:
            needle = search.lower()
            filtered = filtered[
                filtered.apply(
                    lambda row: needle
                    in " ".join(str(value).lower() for value in row.values),
                    axis=1,
                )
            ]
        st.dataframe(filtered, use_container_width=True, hide_index=True)

    with st.expander("View SQL — passenger registry query"):
        st.code(
            """SELECT p.passenger_id,
       CONCAT(p.first_name, ' ', p.last_name) AS full_name,
       p.gender,
       TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
       p.email, p.phone, p.passport_number, p.address, p.date_of_birth,
       c.country_name AS nationality
FROM Passengers p
JOIN Countries c ON p.nationality_country_id = c.country_id
ORDER BY p.last_name, p.first_name

-- TIMESTAMPDIFF(YEAR, ...) avoids storing age as a column (which would
-- require constant updates) — age is always computed from date_of_birth.""",
            language="sql",
        )


# ──────────────────────────────────────────────────────────────────────────────
# ADMIN
# ──────────────────────────────────────────────────────────────────────────────
elif page == "Admin":
    page_header(
        "Admin workspace",
        "Master data and staffing",
        "Inspect the normalized master tables from the synopsis: countries, airports, aircraft, routes, employees, and analytical reports.",
    )

    tab_master, tab_employee, tab_reports = st.tabs(
        ["Master tables", "Add employee", "Reports & Analytics"]
    )

    with tab_master:
        master_tabs = st.tabs(
            ["Countries", "Airports", "Aircraft", "Routes", "Employees"]
        )
        with master_tabs[0]:
            st.dataframe(
                as_df(get_all_countries()), use_container_width=True, hide_index=True
            )
        with master_tabs[1]:
            st.dataframe(
                as_df(get_all_airports()), use_container_width=True, hide_index=True
            )
        with master_tabs[2]:
            st.dataframe(
                as_df(get_all_aircraft()), use_container_width=True, hide_index=True
            )
        with master_tabs[3]:
            st.dataframe(
                as_df(get_all_routes()), use_container_width=True, hide_index=True
            )
        with master_tabs[4]:
            st.dataframe(
                as_df(get_all_employees()), use_container_width=True, hide_index=True
            )

    with tab_employee:
        airports = get_all_airports()
        airport_options = make_options(
            airports,
            lambda a: f"{a['airport_code']} | {a['city']} | {a['country_name']}",
            "airport_id",
        )

        with st.form("employee_form"):
            e1, e2, e3 = st.columns(3)
            with e1:
                first_name = st.text_input("First name")
                last_name = st.text_input("Last name")
                role = st.selectbox(
                    "Role",
                    ["Pilot", "Co-Pilot", "Cabin Crew", "Ground Staff", "Manager"],
                )
            with e2:
                email = st.text_input("Email")
                phone = st.text_input("Contact number")
                salary = st.number_input("Salary", min_value=0.0, step=1000.0)
            with e3:
                hire_date = st.date_input("Hire date", value=date.today())
                dob = st.date_input(
                    "Date of birth",
                    value=date(1990, 1, 1),
                    min_value=date(1950, 1, 1),
                    max_value=date.today(),
                )
                if airport_options:
                    airport_label = st.selectbox(
                        "Airport", list(airport_options.keys())
                    )
                else:
                    airport_label = None
                    st.warning("Airport master data is empty.")
            address = st.text_area("Address", height=80)
            submitted = st.form_submit_button("Add employee", type="primary")

        if submitted:
            if not airport_options:
                st.error("Load airport seed data before adding employees.")
            elif not first_name or not last_name or not email:
                st.warning("First name, last name, and email are required.")
            else:
                employee_id = add_employee(
                    first_name,
                    last_name,
                    role,
                    email,
                    phone,
                    hire_date,
                    salary,
                    airport_options[airport_label],
                    address=address,
                    dob=dob,
                )
                if employee_id:
                    st.success(f"Employee added. ID: {employee_id}")
                else:
                    st.error(
                        "Employee insert failed. Check duplicate email or database constraints."
                    )

    with tab_reports:
        section(
            "Analytical queries",
            "These queries demonstrate GROUP BY, HAVING, aggregate functions, and subqueries as described in the synopsis.",
        )

        r1, r2 = st.columns(2)

        with r1:
            section("Revenue by fare class")
            rev_class = as_df(get_revenue_by_class())
            if rev_class.empty:
                st.info("No confirmed bookings yet.")
            else:
                st.dataframe(rev_class, use_container_width=True, hide_index=True)
            with st.expander("View SQL — GROUP BY + SUM aggregate"):
                st.code(
                    """SELECT af.class_type,
       COUNT(t.transaction_id) AS tickets_sold,
       COALESCE(SUM(t.charge_amount), 0) AS revenue
FROM AirFare af
LEFT JOIN Transactions t ON af.fare_id = t.fare_id
    AND t.booking_status = 'Confirmed'
    AND t.payment_status = 'Paid'
GROUP BY af.class_type
ORDER BY revenue DESC""",
                    language="sql",
                )

        with r2:
            section("Route utilization")
            route_util = as_df(get_route_utilization())
            if route_util.empty:
                st.info("No route data.")
            else:
                st.dataframe(route_util, use_container_width=True, hide_index=True)
            with st.expander("View SQL — multi-table LEFT JOIN + GROUP BY"):
                st.code(
                    """SELECT CONCAT(a1.city, ' -> ', a2.city) AS route,
       COUNT(t.transaction_id) AS confirmed_bookings,
       COALESCE(SUM(t.charge_amount), 0) AS revenue
FROM Route r
JOIN Airport a1 ON r.origin_airport_id      = a1.airport_id
JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
LEFT JOIN Flight f      ON f.route_id  = r.route_id
LEFT JOIN Transactions t ON t.flight_id = f.flight_id
    AND t.booking_status = 'Confirmed'
    AND t.payment_status = 'Paid'
GROUP BY r.route_id, a1.city, a2.city
ORDER BY revenue DESC, confirmed_bookings DESC""",
                    language="sql",
                )

        section("Daily revenue trend")
        daily = as_df(get_daily_revenue())
        if daily.empty:
            st.info("No transactions to report.")
        else:
            st.dataframe(daily, use_container_width=True, hide_index=True)
        with st.expander("View SQL — DATE() grouping + CASE WHEN aggregate"):
            st.code(
                """SELECT DATE(booking_date) AS booking_day,
       COUNT(*) AS transactions,
       SUM(CASE WHEN booking_status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed,
       COALESCE(
           SUM(CASE WHEN payment_status = 'Paid' THEN charge_amount ELSE 0 END), 0
       ) AS revenue
FROM Transactions
GROUP BY DATE(booking_date)
ORDER BY booking_day""",
                language="sql",
            )
