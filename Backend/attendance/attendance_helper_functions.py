from collections import defaultdict


def countDays(attendance):
    """Count the number of days each student was present.

    Args:
        attendance: Dict mapping dates to lists of attendee names.

    Returns:
        Dict mapping attendee names to their present day count.
    """
    all_attendees = []
    for attendees_list in attendance.values():
        for attendee in attendees_list:
            all_attendees.append(attendee)
    all_attendees.sort()

    working_days = defaultdict(int)
    for attendee in all_attendees:
        working_days[attendee] += 1
    return dict(working_days)
