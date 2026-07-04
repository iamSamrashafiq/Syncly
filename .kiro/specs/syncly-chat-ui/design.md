# Technical Design Document — Syncly Chat Screen UI

## Overview

This document describes the technical design for the Chat/Messages screen of the Syncly Flutter app. The implementation follows Clean Architecture with BLoC state management. This phase covers the UI-only milestone: the Chat screen renders with mock data; Supabase integration comes in a later phase.

---

## 1. Folder Structure

```
lib/
├── core/
│   ├── theme/
│   │   ├── app_colors.dart          # Color constants
│   │   ├── app_text_styles.dart     # TextStyle definitions
│   │   └── app_theme.dart           # ThemeData factory
│   └── widgets/
│       └── gradient_bottom_nav_bar.dart  # Shared bottom nav bar widget
│
└── features/
    └── chat/
        ├── domain/
        │   ├── entities/
        │   │   └── conversation.dart        # Conversation entity
        │   └── repositories/
        │       └── conversation_repository.dart  # Abstract repository
        │
        ├── data/
        │   └── repositories/
        │       └── mock_conversation_repository.dart  # Mock implementation
        │
        └── presentation/
            ├── bloc/
            │   ├── conversation_cubit.dart   # Cubit
            │   └── conversation_state.dart   # Sealed state
            ├── screens/
            │   └── chat_screen.dart          # Main screen
            └── widgets/
                ├── search_bar_widget.dart    # Search input
                ├── conversation_tile.dart    # Single tile
                └── avatar_widget.dart        # Circular/rounded-square avatar
```

---

## 2. Core Theme Layer

### `lib/core/theme/app_colors.dart`

Central definition for all color constants used throughout the app.

```dart
class AppColors {
  // Backgrounds
  static const Color backgroundTop    = Color(0xFFEEF2FF);
  static const Color backgroundBottom = Color(0xFFE8ECFF);

  // Text
  static const Color primaryText   = Color(0xFF000100);
  static const Color secondaryText = Color(0xFF5B5B5D);

  // Accent gradient stops
  static const Color gradientStart = Color(0xFFEFA3FF); // magenta
  static const Color gradientEnd   = Color(0xFF3BC2FF); // cyan

  // Surface
  static const Color white        = Color(0xFFFFFFFF);
  static const Color searchBorder = Color(0xFFE0E0E0);
  static const Color navBorder    = Color(0xFFE8E8E8);

  // Badge
  static const Color badgeMagenta = Color(0xFFEFA3FF);

  // Gradients
  static const LinearGradient accentGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [backgroundTop, backgroundBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
```

### `lib/core/theme/app_text_styles.dart`

```dart
class AppTextStyles {
  static const String _family = 'Urbanist';

  static const TextStyle sectionHeader = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w600,  // SemiBold
    fontSize: 20,
    color: AppColors.primaryText,
  );

  static const TextStyle contactName = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    color: AppColors.primaryText,
  );

  static const TextStyle messagePreview = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,  // Regular
    fontSize: 13,
    color: AppColors.secondaryText,
  );

  static const TextStyle messagePreviewTyping = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,
    fontSize: 13,
    fontStyle: FontStyle.italic,
    color: AppColors.secondaryText,
  );

  static const TextStyle timestamp = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.secondaryText,
  );

  static const TextStyle badgeCount = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w500,  // Medium
    fontSize: 11,
    color: AppColors.white,
  );

  static const TextStyle viewAll = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.secondaryText,
  );

  static const TextStyle searchHint = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.secondaryText,
  );

  static const TextStyle avatarInitial = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    color: AppColors.white,
  );
}
```

### `lib/core/theme/app_theme.dart`

```dart
ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gradientStart,
      brightness: Brightness.light,
    ),
    fontFamily: 'Urbanist',
    scaffoldBackgroundColor: AppColors.backgroundTop,
    useMaterial3: true,
  );
}
```

---

## 3. Domain Layer

### `lib/features/chat/domain/entities/conversation.dart`

Immutable entity. No Flutter or Supabase imports.

```dart
class Conversation {
  final String id;
  final String contactName;
  final String? contactAvatarUrl;
  final String lastMessage;
  final DateTime timestamp;
  final int unreadCount;
  final bool isTyping;
  final bool isSystemAccount;

  const Conversation({
    required this.id,
    required this.contactName,
    this.contactAvatarUrl,
    required this.lastMessage,
    required this.timestamp,
    required this.unreadCount,
    required this.isTyping,
    required this.isSystemAccount,
  });
}
```

### `lib/features/chat/domain/repositories/conversation_repository.dart`

Abstract contract. No implementation details.

```dart
abstract class ConversationRepository {
  Future<List<Conversation>> getConversations();
}
```

---

## 4. Data Layer

### `lib/features/chat/data/repositories/mock_conversation_repository.dart`

Implements `ConversationRepository`. Returns hardcoded data — no network calls.

Mock data set (≥ 5 entries):

| # | contactName     | isSystemAccount | isTyping | unreadCount | avatarUrl |
|---|-----------------|-----------------|----------|-------------|-----------|
| 1 | Syncly Official | true            | false    | 0           | null      |
| 2 | Floyd Miles     | false           | false    | 2           | null      |
| 3 | Dianne Russell  | false           | false    | 4           | null      |
| 4 | Cody Fisher     | false           | true     | 2           | null      |
| 5 | Jane Cooper     | false           | false    | 0           | null      |

All `contactAvatarUrl` values are `null` in the mock — this exercises the initials fallback on all personal-contact tiles.

---

## 5. Presentation Layer

### 5.1 BLoC — State

`lib/features/chat/presentation/bloc/conversation_state.dart`

Sealed class pattern (Dart 3):

```dart
sealed class ConversationState {}

class ConversationInitial  extends ConversationState {}
class ConversationLoading  extends ConversationState {}
class ConversationLoaded   extends ConversationState {
  final List<Conversation> conversations;
  ConversationLoaded(this.conversations);
}
class ConversationError    extends ConversationState {
  final String message;
  ConversationError(this.message);
}
```

### 5.2 BLoC — Cubit

`lib/features/chat/presentation/bloc/conversation_cubit.dart`

```dart
class ConversationCubit extends Cubit<ConversationState> {
  final ConversationRepository _repository;

  ConversationCubit(this._repository) : super(ConversationInitial());

  Future<void> loadConversations() async {
    emit(ConversationLoading());
    try {
      final list = await _repository.getConversations();
      emit(ConversationLoaded(list));
    } catch (e) {
      emit(ConversationError(e.toString()));
    }
  }
}
```

### 5.3 ChatScreen

`lib/features/chat/presentation/screens/chat_screen.dart`

- `StatefulWidget` — holds `TextEditingController` for search and calls `loadConversations()` in `initState`.
- Layout: `Scaffold` with no `AppBar`, body is a `Container` with `backgroundGradient`, `SafeArea` wrapping a `Column`:
  1. `SearchBarWidget` (top padding 16)
  2. Section header row (`Message` + `View all`)
  3. `Expanded` → `BlocBuilder<ConversationCubit, ConversationState>` switching on state:
     - `ConversationLoading` → centered `CircularProgressIndicator`
     - `ConversationLoaded` (empty) → centered "No conversations yet"
     - `ConversationLoaded` (non-empty) → filtered `ListView.builder`
     - `ConversationError` → centered error text + Retry `TextButton`
  4. `GradientBottomNavBar` (bottom, activeIndex: 2 for Chat)

**Search filtering logic** — `_filteredConversations` getter:
```
if query is empty → return all conversations
else → return conversations where contactName.toLowerCase().contains(query.toLowerCase())
if filtered is empty → show "No results found" centered widget
```

### 5.4 Widget — SearchBarWidget

`lib/features/chat/presentation/widgets/search_bar_widget.dart`

```
Container (
  decoration: BoxDecoration(
    color: white,
    borderRadius: BorderRadius.circular(30),
    border: Border.all(color: #E0E0E0, width: 1),
  ),
  child: Row(
    children: [
      Icon(Icons.search, color: secondaryText),
      Expanded(TextField(placeholder: "Search here...")),
      Icon(Icons.tune, color: secondaryText),   // sliders/filter icon
    ]
  )
)
```

- `onChanged` callback passed in for filtering.
- No border on focused state (handled by InputDecoration with `border: InputBorder.none`).

### 5.5 Widget — ConversationTile

`lib/features/chat/presentation/widgets/conversation_tile.dart`

Layout (height: ~72px):

```
InkWell(
  onTap: () => onTap(conversation.id),
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        AvatarWidget(conversation),         // 48×48
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: start,
            children: [
              Row(
                children: [
                  Expanded(Text(contactName, style: contactName)),
                  Text(formattedTimestamp, style: timestamp),
                ]
              ),
              Row(
                children: [
                  Expanded(Text(lastMessageOrTyping, style: ...)),
                  if unreadCount > 0 → UnreadBadge(count),
                ]
              ),
            ]
          )
        ),
      ]
    )
  )
)
```

**Timestamp formatting helper:**
- `< 60 min ago` → `"X mins"`
- `≥ 60 min ago` → `"H:MM AM/PM"` using `DateFormat`

**Unread badge widget** (inline or extracted):
```
Container(
  width: 20, height: 20,
  decoration: BoxDecoration(
    color: AppColors.badgeMagenta,
    shape: BoxShape.circle,
  ),
  child: Center(Text(count > 99 ? "99+" : count.toString(), style: badgeCount))
)
```

### 5.6 Widget — AvatarWidget

`lib/features/chat/presentation/widgets/avatar_widget.dart`

Decision tree:
1. `isSystemAccount == true` → `ClipRRect(borderRadius: 12)` wrapping gradient container with "S" initial or logo icon
2. `contactAvatarUrl != null` → `CircleAvatar` with `NetworkImage`
3. fallback → `CircleAvatar` with gradient `ShaderMask` background + initial letter

```dart
// Gradient circle fallback
Container(
  width: 48, height: 48,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    gradient: AppColors.accentGradient,
  ),
  child: Center(Text(initial, style: AppTextStyles.avatarInitial)),
)
```

---

## 6. Shared Widget — GradientBottomNavBar

`lib/core/widgets/gradient_bottom_nav_bar.dart`

Custom widget (not Flutter's `BottomNavigationBar`) to support the gradient pill.

```
Container(
  decoration: BoxDecoration(
    color: white,
    border: Border(top: BorderSide(color: #E8E8E8, width: 1)),
  ),
  height: 64,
  child: Row(
    mainAxisAlignment: spaceAround,
    children: [
      _NavItem(icon: Icons.person_outline, index: 0, activeIndex, onTap),
      _NavItem(icon: Icons.people_outline, index: 1, activeIndex, onTap),
      _NavItem(icon: Icons.chat_bubble_outline, index: 2, activeIndex, onTap),
    ]
  )
)
```

`_NavItem` logic:
- If `index == activeIndex`:
  ```
  Container(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    decoration: BoxDecoration(
      gradient: AppColors.accentGradient,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Icon(icon, color: white, size: 24),
  )
  ```
- Else: `Icon(icon, color: secondaryText, size: 24)` with `SizedBox` min 44×44.

---

## 7. main.dart Changes

```dart
void main() {
  runApp(const SynclyApp());
}

class SynclyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Syncly',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: BlocProvider(
        create: (_) => ConversationCubit(MockConversationRepository()),
        child: const ChatScreen(),
      ),
    );
  }
}
```

---

## 8. Dependencies to Add to pubspec.yaml

| Package             | Version  | Purpose                          |
|---------------------|----------|----------------------------------|
| `flutter_bloc`      | `^9.1.1` | BLoC / Cubit state management    |
| `equatable`         | `^2.0.7` | Value equality for BLoC states   |
| `intl`              | `^0.20.2`| Timestamp formatting (DateFormat)|

> `bloc` is pulled in transitively by `flutter_bloc`. No separate `bloc` entry needed.

---

## 9. Data Flow Diagram

```
ChatScreen (StatefulWidget)
    │  initState → cubit.loadConversations()
    │  TextEditingController → _searchQuery
    │
    ├── BlocBuilder<ConversationCubit, ConversationState>
    │       │
    │       ├── ConversationLoading  → CircularProgressIndicator
    │       ├── ConversationLoaded   → ListView (filtered by _searchQuery)
    │       │       └── ConversationTile × N
    │       │               └── AvatarWidget
    │       └── ConversationError    → Error text + Retry button
    │
    ├── SearchBarWidget (onChanged → setState(_searchQuery))
    │
    └── GradientBottomNavBar (activeIndex: 2)


ConversationCubit
    └── ConversationRepository (abstract)
            └── MockConversationRepository (concrete, returns hardcoded list)
```

---

## 10. Layer Dependency Rules

```
domain      ← no external deps (pure Dart)
data        ← depends on domain only
presentation← depends on domain + data (for DI wiring in main.dart)
core/theme  ← no feature deps (pure Flutter styling)
```

Supabase will later replace `MockConversationRepository` with a `SupabaseConversationRepository` in the data layer — no changes required to domain or presentation.
