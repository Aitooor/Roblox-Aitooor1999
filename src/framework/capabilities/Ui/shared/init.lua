--!strict
-- Ui's descriptor. Client-only: the screens are drawn where the player is, and the server keeps the
-- truth. A capability that owns data exposes it to the client and asks Ui to draw it; nothing here
-- decides a purchase, a claim or a rank.

return {
    Id = "Ui",
    Priority = 0,
}
