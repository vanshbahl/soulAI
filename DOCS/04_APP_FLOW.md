# Flow

```mermaid
flowchart TD
    A[Launch] --> B{Onboarded?}
    B -- No --> O[Welcome, basics, portrait, five choices, interests, intention, shape reveal]
    O --> T[Tabs]
    B -- Yes --> T
    T --> D[Discover]
    T --> M[Matches]
    T --> C[Chats]
    T --> K[Coach]
    T --> Y[You]
    D -- tap --> P[Full profile]
    M -- tap --> P
    P -- like one answer --> N[Note]
    D -- like --> L{Do they like you?}
    N --> L
    L -- Yes --> X[Match moment]
    L -- No --> W[Waiting]
    W -- spark or note, after a moment --> Q[Match toast]
    X --> H[Chat]
    Q --> H
    C --> H
    H -- ask the coach --> K
    K -- use in chat --> H
```

- Undo takes back the last swipe unless it became a match.
- Unmatching deletes the chat, and that person doesn't come back.
- Erase and start over returns to the welcome screen.
