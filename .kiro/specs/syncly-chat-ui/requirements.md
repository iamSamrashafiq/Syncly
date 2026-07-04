# Requirements Document

## Introduction

This document defines the requirements for the **Chat/Messages screen UI** of the Syncly Flutter app — a social/dating chat application. The screen is the primary hub for viewing and searching conversations. It follows Clean Architecture with BLoC state management and Supabase as the backend. The scope for this spec covers only the Chat screen UI, the shared bottom navigation bar, and the supporting domain/data layer stubs needed to render the screen.

## Glossary

- **Chat_Screen**: The main messages/conversations screen the user lands on when the Chat tab is active.
- **Conversation_Tile**: A single row in the conversations list representing one chat thread between the current user and another user or a system account.
- **Bottom_Nav_Bar**: The persistent bottom navigation bar present on all main screens, containing Profile, People, and Chat tabs.
- **Search_Bar**: The rounded pill-shaped search input widget at the top of the Chat_Screen.
- **Unread_Badge**: A magenta circular badge showing the count of unread messages on a Conversation_Tile.
- **System_Account**: An official/system sender (e.g., "Syncly" or an admin account) displayed with a rounded-square icon instead of a circular avatar photo.
- **Typing_Indicator**: A text preview shown as "Typing..." when the other participant is actively composing a message.
- **Gradient_Pill**: A rounded rectangle filled with the accent gradient (magenta → cyan) used as the active tab highlight in the Bottom_Nav_Bar.
- **Accent_Gradient**: A linear gradient from #EFA3FF (magenta) to #3BC2FF (cyan), used for active states and badges.
- **Urbanist**: The custom font family used throughout the app (Regular, Medium, SemiBold weights already present in assets/fonts/).
- **BLoC**: Business Logic Component — the state management pattern used in the presentation layer.
- **ConversationRepository**: The domain-layer interface for fetching and observing conversation data.
- **ConversationCubit**: The BLoC/Cubit that owns Chat_Screen state (loading, loaded, error).

---

## Requirements

### Requirement 1: App Background and Theme

**User Story:** As a user, I want the app to have a consistent soft pastel background, so that the interface feels calm and visually cohesive.

#### Acceptance Criteria

1. THE Chat_Screen SHALL render a background using a vertical linear gradient from `#EEF2FF` at the top to `#E8ECFF` at the bottom.
2. THE Chat_Screen SHALL use the Urbanist font family for all text elements, specifically: section headers, contact names, message previews, timestamps, placeholder text, and button/link labels.
3. THE Chat_Screen SHALL use `#000100` as the primary text color for contact names, section headers, and input text; and `#5B5B5D` as the secondary text color for message previews, timestamps, placeholder text, and supporting captions.
4. THE Chat_Screen SHALL have no AppBar widget (no title bar, no brand name, no hamburger menu).

---

### Requirement 2: Search Bar

**User Story:** As a user, I want a search bar at the top of the messages screen, so that I can quickly find a specific conversation.

#### Acceptance Criteria

1. THE Search_Bar SHALL be displayed as a horizontally full-width, pill-shaped container with a white background and a 1 logical-pixel border in color `#E0E0E0`.
2. THE Search_Bar SHALL display a search icon on the left side of the input field.
3. THE Search_Bar SHALL display a filter/sliders icon on the right side of the input field.
4. IF the search input is empty, THE Search_Bar SHALL display the placeholder text "Search here..." in secondary text color (#5B5B5D).
5. WHEN the user taps the Search_Bar, THE Search_Bar SHALL become active (focused) and display a software keyboard.
6. WHEN the user types in the Search_Bar, THE Chat_Screen SHALL filter the displayed Conversation_Tiles to only show conversations whose contact name contains the entered query (case-insensitive).
7. WHEN all characters are deleted from the search input OR the user taps the clear button, THE Chat_Screen SHALL display the full unfiltered conversations list.
8. WHEN the search query is non-empty and no Conversation_Tiles match, THE Chat_Screen SHALL display a centered "No results found" message in place of the list.

---

### Requirement 3: Conversations Section Header

**User Story:** As a user, I want a clear section header above the conversations list, so that I understand what the list represents and can access additional options.

#### Acceptance Criteria

1. THE Chat_Screen SHALL display the section label "Message" at font size 20sp in SemiBold weight, primary text color (#000100), to the left of the conversations list.
2. THE Chat_Screen SHALL display a "View all" tappable link in Regular weight, secondary text color (#5B5B5D), to the right of the section label on the same row.
3. THE "View all" link SHALL have a minimum tap target size of 44×44 logical pixels.
4. IF the onViewAll callback is null or not provided, THE "View all" link SHALL be rendered but produce no action when tapped.
5. WHEN the user taps "View all" and onViewAll is non-null, THE Chat_Screen SHALL invoke the onViewAll callback (navigation to a full list screen is out of scope for this spec; the callback is a no-op stub for now).

---

### Requirement 4: Conversation Tile Layout

**User Story:** As a user, I want each conversation to show the contact's avatar, name, last message, and time, so that I can quickly scan my chats without opening each one.

#### Acceptance Criteria

1. THE Conversation_Tile SHALL display a circular avatar of 48×48 logical pixels on the left side; IF no image URL is available, THE Conversation_Tile SHALL display a fallback avatar using the first character of the contact's first name (uppercased) centered on an Accent_Gradient background.
2. THE Conversation_Tile SHALL display the contact's display name in SemiBold weight and primary text color (#000100).
3. THE Conversation_Tile SHALL display the last message preview in Regular weight and secondary text color (#5B5B5D), truncated to a single line with ellipsis if it exceeds the available width.
4. THE Conversation_Tile SHALL display the message timestamp in the top-right corner in Regular weight, secondary text color (#5B5B5D), formatted as "X mins" for times less than 60 minutes ago, or "H:MM AM/PM" for older messages.
5. WHEN a conversation has one or more unread messages, THE Conversation_Tile SHALL display an Unread_Badge in the bottom-right area showing the unread count, capped at display value "99+" for counts exceeding 99.
6. THE Unread_Badge SHALL be a filled circle of 20×20 logical pixels using magenta color (#EFA3FF) with white count text in Medium weight at 11sp.
7. WHEN the contact is currently typing (isTyping is true), THE Conversation_Tile SHALL display "Typing..." as the last message preview text in italic style using secondary text color (#5B5B5D), replacing the actual last message text.
8. WHEN the user taps a Conversation_Tile, THE Chat_Screen SHALL invoke the registered onConversationTap callback with the conversation ID (navigation to Chat Detail screen is out of scope for this spec).

---

### Requirement 5: System Account Tile

**User Story:** As a user, I want official system accounts to look distinct from personal contacts, so that I can immediately recognize them.

#### Acceptance Criteria

1. IF a Conversation_Tile represents a System_Account (isSystemAccount is true), THEN THE Conversation_Tile SHALL display a 48×48 logical pixel container with 12 logical pixel corner radius instead of a circular avatar.
2. IF a Conversation_Tile represents a System_Account, THEN THE Conversation_Tile SHALL display the app logo asset inside the rounded-square container; IF the logo asset is unavailable, THEN THE Conversation_Tile SHALL fall back to displaying the first character of the system account name on an Accent_Gradient background.
3. IF a Conversation_Tile represents a System_Account, THEN THE Conversation_Tile SHALL otherwise follow all standard Conversation_Tile layout rules from Requirement 4 (name, last message, timestamp, unread badge).

---

### Requirement 6: Conversations List Behavior

**User Story:** As a user, I want the conversations list to be scrollable and load its data from the domain layer, so that I always see my most recent messages.

#### Acceptance Criteria

1. THE Chat_Screen SHALL render the conversations list as a vertically scrollable ListView.
2. WHEN the ConversationCubit emits a loading state, THE Chat_Screen SHALL display a centered CircularProgressIndicator whose foreground stroke color is the Accent_Gradient start color (#EFA3FF).
3. WHEN the ConversationCubit emits a loaded state with a non-empty list, THE Chat_Screen SHALL render one Conversation_Tile per conversation in the provided order.
4. WHEN the ConversationCubit emits a loaded state with an empty list, THE Chat_Screen SHALL display a centered empty-state message "No conversations yet" in secondary text color.
5. WHEN the ConversationCubit emits an error state, THE Chat_Screen SHALL display a centered error message with a "Retry" button; WHEN the user taps the Retry button, THE Chat_Screen SHALL call ConversationCubit.loadConversations().
6. WHEN the ChatScreen widget enters its initState lifecycle method for the first time, THE Chat_Screen SHALL call ConversationCubit.loadConversations().

---

### Requirement 7: Bottom Navigation Bar

**User Story:** As a user, I want a persistent bottom navigation bar with three tabs, so that I can switch between the main sections of the app.

#### Acceptance Criteria

1. THE Bottom_Nav_Bar SHALL contain exactly three navigation items: Profile (person icon), People (discover/users icon), and Chat (speech bubble icon), in that left-to-right order.
2. THE Bottom_Nav_Bar SHALL have a white (#FFFFFF) background with a top border of 1 logical pixel in color `#E8E8E8`.
3. WHEN the Chat tab is the active tab, THE Bottom_Nav_Bar SHALL display the Chat icon inside a Gradient_Pill (Accent_Gradient: #EFA3FF → #3BC2FF, horizontal linear gradient, borderRadius: 24).
4. WHEN the Chat tab is the active tab, THE Bottom_Nav_Bar SHALL display the Chat icon in white (#FFFFFF).
5. WHILE a tab is not the active tab, THE Bottom_Nav_Bar SHALL display its icon in secondary text color (#5B5B5D) without any pill background.
6. WHEN the user taps a Bottom_Nav_Bar tab, THE Bottom_Nav_Bar SHALL invoke the registered onTabSelected callback with the new index (0 = Profile, 1 = People, 2 = Chat).
7. THE Bottom_Nav_Bar SHALL have a minimum tap target size of 44×44 logical pixels per tab item for accessibility.

---

### Requirement 8: Clean Architecture Layer Structure

**User Story:** As a developer, I want the Chat screen code organized into domain, data, and presentation layers, so that the codebase remains maintainable and testable as the app grows.

#### Acceptance Criteria

1. THE Chat_Screen code SHALL be organized under `lib/features/chat/` with subdirectories: `domain/`, `data/`, and `presentation/`.
2. THE domain layer SHALL define a `Conversation` entity with fields: `id` (String), `contactName` (String), `contactAvatarUrl` (String?), `lastMessage` (String), `timestamp` (DateTime), `unreadCount` (int), `isTyping` (bool), `isSystemAccount` (bool).
3. THE domain layer SHALL define a `ConversationRepository` abstract class with a method `Future<List<Conversation>> getConversations()`.
4. THE data layer SHALL provide a `MockConversationRepository` that implements `ConversationRepository` and returns a hardcoded list of at least 5 sample conversations (including one System_Account entry and one with `isTyping: true`).
5. THE presentation layer SHALL define a `ConversationCubit` that consumes `ConversationRepository` and emits a sealed `ConversationState` with variants: `ConversationInitial`, `ConversationLoading`, `ConversationLoaded(List<Conversation>)`, `ConversationError(String message)`; WHEN `ConversationRepository.getConversations()` throws an exception, THE ConversationCubit SHALL emit `ConversationError` with the exception's message.
6. THE presentation layer SHALL define `ChatScreen` as a `StatefulWidget` (required to hold the search TextEditingController and call loadConversations in initState) that reads state from `ConversationCubit` and renders the UI.
7. THE Chat_Screen SHALL NOT import or reference Supabase directly; all data access SHALL go through `ConversationRepository`.
8. THE domain layer SHALL have no dependencies on the data or presentation layers; the data layer MAY depend on domain; the presentation layer MAY depend on domain and data.

---

### Requirement 9: Mock Data and Initial Entry Point

**User Story:** As a developer, I want the app to launch directly to the Chat screen with mock data, so that I can preview and iterate on the UI without a live backend.

#### Acceptance Criteria

1. THE `main.dart` file SHALL be updated to run the app with `ChatScreen` (wrapped in a `BlocProvider` supplying `ConversationCubit` backed by `MockConversationRepository`) as the home screen.
2. THE app SHALL declare all three Urbanist font weights (Regular, Medium, SemiBold) in `pubspec.yaml` and reference them in `ThemeData.textTheme` as the default font family.
3. THE app SHALL apply a light theme (`Brightness.light`) with the primary seed color set to `Color(0xFFEFA3FF)`.
4. THE mock data SHALL contain at least 5 entries including: exactly one System_Account entry (isSystemAccount: true), exactly one entry with isTyping: true, at least one entry with unreadCount ≥ 1, and at least two entries with contactAvatarUrl: null to exercise the initials fallback.
