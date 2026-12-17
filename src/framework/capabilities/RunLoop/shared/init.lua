--!strict
-- RunLoop's descriptor: identity and composition facts for every realm.
--
-- Server-authoritative run-end detection and restart flow, paired with a
-- themed Run Summary / Play Again modal on the client.

return {
    Id = "RunLoop",
    Depends = { "Ui" },
    Priority = 0,
}
