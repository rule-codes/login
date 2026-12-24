#if Store
    internal import Login
    internal import Time

    extension Login {
        typealias Seconds = Time.Instant.Offset<Time.Epoch.Unix, Time.Second>
    }
#endif
