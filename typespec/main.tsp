import "@typespec/http";

using TypeSpec.Http;

@service(#{ title: "Календарь звонков" })
@server("http://127.0.0.1:8000", "Local development")
@doc("API for creating meeting types, finding availability, and booking calls.")
namespace CallBooking;

@format("uuid")
@doc("UUID used for server-generated meeting type and booking identifiers.")
@example("8e03978e-40d5-43e8-bc93-6894a57f9324")
scalar Identifier extends string;

@doc("Meeting type name containing at least one non-whitespace character.")
@minLength(1)
@maxLength(120)
@pattern("\\S")
scalar MeetingTypeName extends string;

@doc("Description shown with the meeting type.")
@maxLength(2000)
scalar MeetingTypeDescription extends string;

@doc("Meeting duration in whole minutes.")
@minValue(1)
@maxValue(540)
scalar MeetingDurationMinutes extends int32;

@doc("Required guest name.")
@minLength(1)
@maxLength(200)
scalar GuestName extends string;

@doc("Required guest email address.")
@format("email")
@maxLength(254)
scalar GuestEmail extends string;

alias GuestContact = {
  @doc("Required guest name.")
  @example("Алексей Иванов")
  guestName: GuestName;

  @doc("Required guest email address.")
  @example("alex@example.com")
  guestEmail: GuestEmail;
};

@doc("A meeting offer configured by the calendar owner.")
@example(#{
  id: "8e03978e-40d5-43e8-bc93-6894a57f9324",
  name: "Знакомство",
  description: "Короткий вводный разговор",
  durationMinutes: 30
})
model MeetingType {
  @doc("Server-generated UUID.")
  @example("8e03978e-40d5-43e8-bc93-6894a57f9324")
  id: Identifier;

  @doc("Human-readable name.")
  @example("Знакомство")
  name: MeetingTypeName;

  @doc("Description shown with the meeting type.")
  @example("Короткий вводный разговор")
  description: MeetingTypeDescription;

  @doc("Meeting duration in whole minutes.")
  @example(30)
  durationMinutes: MeetingDurationMinutes;
}

@doc("Required fields for creating a meeting type.")
@example(#{
  name: "Знакомство",
  description: "Короткий вводный разговор",
  durationMinutes: 30
})
model CreateMeetingTypeRequest {
  @doc("Human-readable name.")
  @example("Знакомство")
  name: MeetingTypeName;

  @doc("Description shown with the meeting type.")
  @example("Короткий вводный разговор")
  description: MeetingTypeDescription;

  @doc("Meeting duration in whole minutes.")
  @example(30)
  durationMinutes: MeetingDurationMinutes;
}

@doc("Availability for one meeting type and one Europe/Moscow calendar date. The date must be today and the following 13 Moscow calendar dates (14 dates total); a date outside this window returns 422. Candidate starts are Monday through Friday, strictly in the future, and only at :00 or :30. Each meeting must end at or before 18:00. Starts overlapping an existing booking of any meeting type are excluded. Booking intervals are [startAt, endAt), so adjacent bookings do not overlap.")
@example(#{
  meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
  date: plainDate.fromISO("2026-12-21"),
  timeZone: "Europe/Moscow",
  availableStarts: #[offsetDateTime.fromISO("2026-12-21T11:00:00+03:00")]
})
model AvailabilityResponse {
  @doc("The requested meeting type.")
  @example("8e03978e-40d5-43e8-bc93-6894a57f9324")
  meetingTypeId: Identifier;

  @doc("The requested local calendar date.")
  @example(plainDate.fromISO("2026-12-21"))
  date: plainDate;

  @doc("IANA time zone used to interpret the date and schedule.")
  @example("Europe/Moscow")
  timeZone: "Europe/Moscow";

  @doc("Available starts in ascending order: weekdays only, strictly in the future, on the :00 or :30 grid, and with the meeting ending no later than 18:00. Starts overlapping bookings of any meeting type are excluded. Booking intervals are [startAt, endAt), so adjacency is allowed.")
  @example(#[offsetDateTime.fromISO("2026-12-21T11:00:00+03:00")])
  availableStarts: offsetDateTime[];
}

@doc("Guest details and requested meeting time.")
@example(#{
  meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
  startAt: offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"),
  guestName: "Алексей Иванов",
  guestEmail: "alex@example.com"
})
model CreateBookingRequest {
  @doc("Existing meeting type identifier.")
  @example("8e03978e-40d5-43e8-bc93-6894a57f9324")
  meetingTypeId: Identifier;

  @doc("RFC 3339 start time with an explicit UTC offset.")
  @example(offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"))
  startAt: offsetDateTime;

  ...GuestContact;
}

@doc("A confirmed booking and the information needed to display it.")
@example(#{
  id: "987ea1d2-f111-4b6e-9f7d-3511c0c79e15",
  meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
  meetingTypeName: "Знакомство",
  startAt: offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"),
  endAt: offsetDateTime.fromISO("2026-12-21T11:30:00+03:00"),
  guestName: "Алексей Иванов",
  guestEmail: "alex@example.com"
})
model Booking {
  @doc("Server-generated booking UUID.")
  @example("987ea1d2-f111-4b6e-9f7d-3511c0c79e15")
  id: Identifier;

  @doc("Meeting type identifier.")
  @example("8e03978e-40d5-43e8-bc93-6894a57f9324")
  meetingTypeId: Identifier;

  @doc("Meeting type name at booking time.")
  @example("Знакомство")
  meetingTypeName: MeetingTypeName;

  @doc("RFC 3339 start time with an explicit UTC offset.")
  @example(offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"))
  startAt: offsetDateTime;

  @doc("RFC 3339 end time with an explicit UTC offset.")
  @example(offsetDateTime.fromISO("2026-12-21T11:30:00+03:00"))
  endAt: offsetDateTime;

  ...GuestContact;
}

@doc("Standard error body returned for client-visible API errors.")
@example(#{
  code: "BOOKING_CONFLICT",
  message: "Это время уже занято. Выберите другое время."
})
model ApiError {
  @doc("Stable machine-readable error code.")
  @example("BOOKING_CONFLICT")
  code: "VALIDATION_ERROR" | "INVALID_BOOKING_START" | "MEETING_TYPE_NOT_FOUND" | "BOOKING_CONFLICT";

  @doc("Human-readable error message in Russian.")
  @example("Это время уже занято. Выберите другое время.")
  message: string;
}

@tag("Meeting types")
@route("/api/meeting-types")
namespace MeetingTypes {
  @get
  @opExample(#{
    returnType: #[#{
      id: "8e03978e-40d5-43e8-bc93-6894a57f9324",
      name: "Знакомство",
      description: "Короткий вводный разговор",
      durationMinutes: 30
    }]
  })
  @doc("List meeting types.")
  op list(): MeetingType[];

  @post
  @opExample(#{
    parameters: #{request: #{
      name: "Знакомство",
      description: "Короткий вводный разговор",
      durationMinutes: 30
    }}
  }, #{title: "Create a meeting type"})
  @opExample(#{
    returnType: #{
      _: 201,
      body: #{
        id: "8e03978e-40d5-43e8-bc93-6894a57f9324",
        name: "Знакомство",
        description: "Короткий вводный разговор",
        durationMinutes: 30
      }
    }
  }, #{title: "Created meeting type"})
  @opExample(#{
    returnType: #{
      _: 422,
      body: #{
        code: "VALIDATION_ERROR",
        message: "Проверьте обязательные поля и ограничения значений."
      }
    }
  }, #{title: "Invalid meeting type"})
  @doc("Create a meeting type.")
  op create(@body @doc("Meeting type fields to create.") request: CreateMeetingTypeRequest):
    | {
        @statusCode _: 201;
        @body body: MeetingType;
      }
    | {
        @statusCode _: 422;
        @body body: ApiError;
      };
}

@tag("Availability")
@route("/api/meeting-types/{meeting_type_id}/availability")
@get
@opExample(#{
  parameters: #{
    meeting_type_id: "8e03978e-40d5-43e8-bc93-6894a57f9324",
    date: plainDate.fromISO("2026-12-21")
  },
  returnType: #{
    _: 200,
    body: #{
      meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
      date: plainDate.fromISO("2026-12-21"),
      timeZone: "Europe/Moscow",
      availableStarts: #[offsetDateTime.fromISO("2026-12-21T11:00:00+03:00")]
    }
  }
}, #{title: "Available starts"})
@opExample(#{
  returnType: #{
    _: 404,
    body: #{
      code: "MEETING_TYPE_NOT_FOUND",
      message: "Тип встречи не найден."
    }
  }
}, #{title: "Unknown meeting type"})
@opExample(#{
  returnType: #{
    _: 422,
    body: #{
      code: "VALIDATION_ERROR",
      message: "Дата должна входить в окно доступности."
    }
  }
}, #{title: "Date outside the availability window"})
@doc("List available start times for a meeting type and one Europe/Moscow calendar date. The date must be today and the following 13 Moscow calendar dates (14 dates total); a date outside this window returns 422. The schedule is Monday through Friday, 09:00 to 18:00. Starts must be strictly in the future and on the :00 or :30 grid; a meeting may end exactly at 18:00 but not later. Exclude starts overlapping any existing booking, regardless of meeting type. Booking intervals are [startAt, endAt), so adjacent bookings are allowed.")
op getAvailability(
  @path @doc("UUID of the meeting type.") meeting_type_id: Identifier,
  @query @doc("Europe/Moscow calendar date in YYYY-MM-DD format, limited to today and the next 13 calendar dates inclusive; a date outside this window returns 422.") date: plainDate,
):
  | {
      @statusCode _: 200;
      @body body: AvailabilityResponse;
    }
  | {
      @statusCode _: 404;
      @body body: ApiError;
    }
  | {
      @statusCode _: 422;
      @body body: ApiError;
    };

@tag("Bookings")
@route("/api/bookings")
namespace Bookings {
  @post
  @opExample(#{
    parameters: #{request: #{
      meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
      startAt: offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"),
      guestName: "Алексей Иванов",
      guestEmail: "alex@example.com"
    }}
  }, #{title: "Create a booking"})
  @opExample(#{
    returnType: #{
      _: 201,
      body: #{
        id: "987ea1d2-f111-4b6e-9f7d-3511c0c79e15",
        meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
        meetingTypeName: "Знакомство",
        startAt: offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"),
        endAt: offsetDateTime.fromISO("2026-12-21T11:30:00+03:00"),
        guestName: "Алексей Иванов",
        guestEmail: "alex@example.com"
      }
    }
  }, #{title: "Created booking"})
  @opExample(#{
    returnType: #{
      _: 404,
      body: #{
        code: "MEETING_TYPE_NOT_FOUND",
        message: "Тип встречи не найден."
      }
    }
  }, #{title: "Unknown meeting type"})
  @opExample(#{
    returnType: #{
      _: 409,
      body: #{
        code: "BOOKING_CONFLICT",
        message: "Это время уже занято. Выберите другое время."
      }
    }
  }, #{title: "Booking conflict"})
  @opExample(#{
    returnType: #{
      _: 422,
      body: #{
        code: "INVALID_BOOKING_START",
        message: "Выбранное начало не входит в расписание."
      }
    }
  }, #{title: "Invalid booking start"})
  @doc("Create a booking by atomically revalidating the start against the Europe/Moscow schedule and all existing bookings, regardless of meeting type. The schedule covers today and the following 13 Moscow calendar dates (14 dates total), Monday through Friday from 09:00; starts must be strictly in the future and on the :00 or :30 grid, and the meeting must end at or before 18:00. A structurally valid interval that overlaps an existing booking returns 409 BOOKING_CONFLICT, including after stale availability, when refreshed availability omits the occupied start, or when concurrent requests compete. Booking intervals are [startAt, endAt), so adjacent bookings do not conflict. Return 422 INVALID_BOOKING_START only when the start violates the schedule; occupancy alone must never produce 422.")
  op create(
    @body @doc("Meeting type, requested start, and guest contact details.") request: CreateBookingRequest
  ):
    | {
        @statusCode _: 201;
        @body body: Booking;
      }
    | {
        @statusCode _: 404;
        @body body: ApiError;
      }
    | {
        @statusCode _: 409;
        @body body: ApiError;
      }
    | {
        @statusCode _: 422;
        @body body: ApiError;
      };

  @get
  @opExample(#{
    returnType: #[#{
      id: "987ea1d2-f111-4b6e-9f7d-3511c0c79e15",
      meetingTypeId: "8e03978e-40d5-43e8-bc93-6894a57f9324",
      meetingTypeName: "Знакомство",
      startAt: offsetDateTime.fromISO("2026-12-21T11:00:00+03:00"),
      endAt: offsetDateTime.fromISO("2026-12-21T11:30:00+03:00"),
      guestName: "Алексей Иванов",
      guestEmail: "alex@example.com"
    }]
  })
  @doc("List only bookings whose start is strictly in the future, sorted by startAt in ascending order. Each booking includes its meeting type and guest name and email.")
  op list(): Booking[];
}

@tag("Health")
@route("/health")
@get
@opExample(#{returnType: #{status: "ok"}})
@doc("Return a successful response for health checks.")
op healthCheck(): HealthResponse;

@doc("Health-check response.")
@example(#{status: "ok"})
model HealthResponse {
  @example("ok")
  status: "ok";
}
