/** Where this copy comes from. `APP_STORE=1 ./build.sh` builds the one for the Mac App Store. */
enum Distribution {
    #if APP_STORE
    static let isAppStore = true
    #else
    static let isAppStore = false
    #endif
}
