# Mars-Mobile-App Project Overview

## 1. Introduction

Mars-Mobile-App is a Flutter-based mobile application designed for event management and participation. It allows users to browse events, register for them, rate them, and comment on them. Administrators have access to additional features, including event management and viewing aggregated and specific event statistics.

The backend is powered by a .NET Core/C# API which interacts with an Azure SQL Server database.

## 2. Technology Stack

*   **Mobile Application:** Flutter (Dart)
*   **Backend API:** .NET Core (C#)
*   **Database:** Azure SQL Server
*   **API Hosting:** Azure Web Apps (presumably, based on URLs like `marsapi2025.azurewebsites.net`)

## 3. High-Level Folder Structure

The project root `c:\Users\josias\dev\Mars-Mobile-App\` contains several standard Flutter folders (`android`, `ios`, `web`, etc.), along with:

*   **`lib/`**: Contains all the Dart code for the Flutter mobile application.
*   **`DataBase/`**: Contains the .NET backend API project and SQL database schema scripts.
*   **`assets/`**: Contains static assets like images used by the Flutter app.
*   **`pubspec.yaml`**: Flutter project manifest, manages dependencies.
*   Other configuration files (e.g., `.gitignore`, `analysis_options.yaml`).

## 4. `lib/` Folder (Flutter Application)

This folder houses the entire frontend logic of the Mars-Mobile-App.

*   **`main.dart`**: The entry point for the Flutter application. It typically initializes the app and sets up initial routing.

*   **Key Subfolders:**
    *   **`accountPages/`**: Contains Dart files for user account management screens (e.g., profile view, edit profile).
        *   `account.dart`
    *   **`AdminHome/`**: Features and screens specific to administrators.
        *   `adminHome.dart`: Main dashboard or landing page for administrators.
        *   `past_events_admin.dart`: Potentially for managing past events from an admin perspective.
        *   `Statistics/`:
            *   `statistics_page.dart`: Displays aggregated statistics for all events (total comments, total ratings, average rating, total subscribers, total revenue). Fetches data from `/api/Statistics/aggregated`.
            *   `past_event_specific_stats_page.dart`: Lists past events. Fetches data from `/api/Evento/past`. Tapping an event navigates to `EventDetailStatsPage`.
            *   `event_detail_stats_page.dart`: Displays detailed statistics for a single event passed to it (name, date, comments, ratings, average rating, subscribers, revenue).
    *   **`eventsPages/`**: Screens related to viewing and interacting with events.
        *   `events.dart`: Likely displays a list of current/upcoming events.
        *   `event_comment_page.dart`: Allows users to view and add comments for a specific event. Interacts with comment-related API endpoints.
        *   `event_rating_page.dart`: Allows users to submit a star rating for an event. Submits data to `/api/Avaliacao`.
        *   `past_events.dart`: Allows users to view past events they might have attended.
    *   **`homePages/`**: Contains the main home screen(s) for regular users.
        *   `home.dart`, `home 2.dart`
    *   **`loginPages/`**: User authentication screens.
        *   `login.dart`, `loginErrorPage.dart`, `loginv2`
    *   **`paymentPages/`**: Screens for handling event payments.
        *   `payment.dart`
    *   **`registerPages/`**: User registration screens.
        *   `register.dart`, `registerErrorPage.dart`, `register_2.dart`
    *   **`subscriptionPages/`**: Manages event subscriptions for users.
        *   `subscribeEventDetailsPage.dart`, `subscription.dart`
    *   **`ticketPages/`**: Displays user tickets for events.
        *   `Ticket.dart`
    *   **`userListPages/`**: (Potentially for admins) Displays a list of users.
        *   `userList.dart`
    *   **`scroll_pages.dart`**: A utility or common scrolling page widget.

*   **Common Patterns:**
    *   **State Management:** (The specific pattern isn't detailed, but typically `StatefulWidget` is used, potentially with providers or other state management solutions for more complex states).
    *   **API Interaction:** Uses the `http` package to make requests to the .NET backend API to fetch and submit data. JSON is used for data exchange.
    *   **Navigation:** Uses Flutter's `Navigator` for screen transitions.

## 5. `DataBase/` Folder (Backend API & Database)

This folder contains the .NET Core/C# API project and SQL scripts that define the database structure.

*   ### `API/` Subfolder (MarsApp.API Project)
    This is the ASP.NET Core project providing the backend RESTful services.

    *   **`Controllers/`**: Contains C# classes that handle incoming HTTP requests and define API endpoints.
        *   `AvaliacaoController.cs`: Manages event ratings.
            *   `POST /api/Avaliacao`: Accepts new ratings. Crucially, this controller is now responsible for updating `TotalAvaliacoes` and calling `sp_AtualizarMediaAvaliacaoEvento` on the `Evento` table after a new rating is saved.
        *   `ComentarioController.cs`: Manages event comments.
        *   `EventoController.cs`: Manages event data.
            *   `GET /api/Evento`: Returns all events (as `EventoDto`).
            *   `GET /api/Evento/{id:int}`: Returns a specific event by ID (as `EventoDto`), including its statistics.
            *   `GET /api/Evento/past`: Returns all events where `IsPastEvent = true` (as `List<EventoDto>`), including their statistics.
            *   Other `POST`, `PUT`, `DELETE` methods for event management.
        *   `InscricaoController.cs`: Manages event registrations/subscriptions.
        *   `StatisticsController.cs`: Provides endpoints for aggregated statistics.
            *   `GET /api/Statistics/aggregated`: Returns `AggregatedStatisticsDto` with overall totals for comments, ratings, average rating, subscribers, and revenue.
        *   `UtilizadorController.cs`: Manages user data and authentication.
        *   Other controllers manage specific entities like `Bilhete`, `FilaEspera`, `MetodoPagamento`, `Orador`, `Polo`, `Sala`, `TipoEvento`.
    *   **`Data/`**: Typically contains the Entity Framework Core `DbContext`.
        *   `ApplicationDbContext.cs` (presumably): Defines the database context, mapping C# models to database tables and handling database sessions.
    *   **`DTOs/` (Data Transfer Objects):** C# classes that define the structure of data sent to and from the API. This helps decouple API contracts from database models.
        *   `EventoDto.cs`: Used for sending event data to the client. Includes fields like `EventoID`, `Nome`, `DataEvento`, `IsPastEvent`, and now also `TotalComentarios`, `TotalAvaliacoes`, `MediaAvaliacoes`, `Preco`, `TotalRevenue`.
        *   `CriarAvaliacaoDto.cs`: Used for receiving new rating data from the client.
        *   `AggregatedStatisticsDto.cs`: Used for sending overall statistics. Includes `TotalComentarios`, `TotalAvaliacoes`, `MediaAvaliacoes`, `TotalSubscribers`, `TotalOverallRevenue`.
        *   Other DTOs for different entities and operations.
    *   **`Models/`**: C# classes that represent the database entities (tables).
        *   `Evento.cs`: Maps to the `Evento` table. Includes `EventoID`, `Nome`, `Descricao`, `DataEvento`, `IsPastEvent`, `Preco`, and the important pre-calculated fields: `TotalComentarios`, `TotalAvaliacoes`, `MediaAvaliacoes`.
        *   `Avaliacao.cs`: Maps to the `Avaliacao` table.
        *   `Utilizador.cs`: Maps to the `Utilizador` table.
        *   Other models mapping to their respective tables.
    *   **`Program.cs` / `Startup.cs`**: Configures the API application, including services, dependency injection (like `ApplicationDbContext` and `ILogger`), middleware, and routing.

*   ### SQL Scripts
    These files define and manage the database schema and potentially some business logic within the database.

    *   **`Create Table.sql`**: Contains `CREATE TABLE` statements for all database tables (`Evento`, `Utilizador`, `Avaliacao`, `Comentario`, `Inscricao`, etc.). Defines columns, data types, primary keys, foreign keys, and constraints.
        *   **Key Table `Evento`**: Notably includes `TotalComentarios`, `TotalAvaliacoes`, and `MediaAvaliacoes` columns, which are intended to store pre-calculated statistics for each event.
    *   **`Stored Procedures.sql`**: Contains `CREATE PROCEDURE` statements.
        *   `dbo.sp_AtualizarMediaAvaliacaoEvento`: Takes an `EventoID`, calculates the average rating from the `Avaliacao` table, and updates the `MediaAvaliacoes` column in the `Evento` table for that specific event. This SP is called by the `AvaliacaoController` when a new rating is posted.
        *   Other procedures for tasks like adding users, creating events, etc.
    *   **`views.sql`**: Contains `CREATE VIEW` statements.
        *   `dbo.vw_EventosCompletos`: A view that joins `Evento` with related tables (like `TipoEvento`, `Sala`, `Polo`) to provide a comprehensive look at event details, including the pre-calculated statistics fields from the `Evento` table.
        *   Other views for different reporting or data aggregation needs.
    *   **`Funcoes.sql`**: Would contain user-defined SQL functions if any are used.

## 6. Interaction Flow (Statistics Example)

1.  **User Rates Event (Flutter App):**
    *   User on `event_rating_page.dart` submits a rating.
    *   The app makes a `POST` request to `/api/Avaliacao` on the .NET API, sending `UtilizadorID`, `EventoID`, and `Nota`.

2.  **API Processes Rating (`AvaliacaoController.cs`):**
    *   The new rating is saved to the `dbo.Avaliacao` table.
    *   The controller then updates the `TotalAvaliacoes` field for the specific `EventoID` in the `dbo.Evento` table.
    *   The controller executes the `dbo.sp_AtualizarMediaAvaliacaoEvento` stored procedure, passing the `EventoID`.
    *   The stored procedure recalculates the average rating for that event and updates `MediaAvaliacoes` in the `dbo.Evento` table.

3.  **Admin Views Aggregated Statistics (Flutter App):**
    *   Admin navigates to `statistics_page.dart`.
    *   The app makes a `GET` request to `/api/Statistics/aggregated`.
    *   `StatisticsController.cs` fetches all events, sums their `TotalComentarios`, `TotalAvaliacoes`, `CurrentSubscribers`, and `(CurrentSubscribers * Preco)`, and calculates the average of `MediaAvaliacoes` from the `Evento` table.
    *   The aggregated data is returned to the app as `AggregatedStatisticsDto` and displayed.

4.  **Admin Views Specific Past Event Statistics (Flutter App):**
    *   Admin navigates from `statistics_page.dart` to `past_event_specific_stats_page.dart`.
    *   The app makes a `GET` request to `/api/Evento/past`.
    *   `EventoController.cs` fetches all events where `IsPastEvent = true`, mapping them to `EventoDto` (which includes `TotalComentarios`, `TotalAvaliacoes`, `MediaAvaliacoes`, `CurrentSubscribers`, `TotalRevenue`).
    *   The list of past events is displayed. Admin taps an event.
    *   The app navigates to `event_detail_stats_page.dart`, passing the selected `EventoDto`.
    *   This page displays the detailed statistics for that single event from the passed DTO.

This overview should provide a good starting point for understanding the project's architecture and key components.
