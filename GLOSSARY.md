# Call booking

This context describes scheduling calls between one calendar owner and guests.

## Language

**Calendar owner**: The single person who offers their calendar for **Meeting type** bookings and
manages those types and the **Upcoming booking** list. _Avoid_: Administrator, account owner

**Guest**:
A person who books a meeting without creating an account.
_Avoid_: Customer, user

**Meeting type**: A reusable description of a meeting offered by the **Calendar owner**, including
its name, description, and duration. _Avoid_: Event type, appointment type

**Availability start**: A future local start time that fits the schedule for a selected
**Meeting type** and does not overlap a **Booking**. _Avoid_: Slot, free time

**Booking**: A confirmed meeting between a **Guest** and the **Calendar owner**, associated with one
**Meeting type** and a start and end time. _Avoid_: Reservation, appointment

**Booking interval**: The period from a **Booking**'s start, included, to its end, excluded; two
intervals may meet at an endpoint without overlapping. _Avoid_: Time range

**Upcoming booking**: A **Booking** whose start is still in the future, shown to the
**Calendar owner** in start-time order. _Avoid_: Future event

**Availability window**:
The 14 local calendar dates beginning today, during which an **Availability start** may be offered.
_Avoid_: Two-week period
