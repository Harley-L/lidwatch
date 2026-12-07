// lidwatch: event-driven replacement for noclamshell polling.
// On lid close: blank + lock displays instantly, then sleep the Mac.
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/pwr_mgt/IOPM.h>
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <spawn.h>
#include <sys/wait.h>
#include <stdio.h>

extern char **environ;

static void run_pmset(const char *arg) {
    pid_t pid;
    char *argv[] = {"/usr/bin/pmset", (char *)arg, NULL};
    if (posix_spawn(&pid, argv[0], NULL, NULL, argv, environ) == 0)
        waitpid(pid, NULL, 0);
}

static void on_lid_closed(void) {
    run_pmset("displaysleepnow");
    run_pmset("sleepnow");
}

static int lid_closed(io_service_t root) {
    CFTypeRef v = IORegistryEntryCreateCFProperty(root, CFSTR(kAppleClamshellStateKey),
                                                  kCFAllocatorDefault, 0);
    int closed = (v == kCFBooleanTrue);
    if (v) CFRelease(v);
    return closed;
}

static void cb(void *ref, io_service_t svc, natural_t type, void *arg) {
    if (type == kIOPMMessageClamshellStateChange &&
        ((uintptr_t)arg & kClamshellStateBit))
        on_lid_closed();
}

int main(void) {
    io_service_t root = IOServiceGetMatchingService(kIOMainPortDefault,
                                                    IOServiceMatching("IOPMrootDomain"));
    if (!root) { fprintf(stderr, "IOPMrootDomain not found\n"); return 1; }

    IONotificationPortRef port = IONotificationPortCreate(kIOMainPortDefault);
    io_object_t note;
    if (IOServiceAddInterestNotification(port, root, kIOGeneralInterest, cb, NULL, &note)
        != KERN_SUCCESS) { fprintf(stderr, "notification failed\n"); return 1; }
    CFRunLoopAddSource(CFRunLoopGetCurrent(),
                       IONotificationPortGetRunLoopSource(port), kCFRunLoopDefaultMode);

    if (lid_closed(root)) on_lid_closed();   // already closed at startup
    CFRunLoopRun();
    return 0;
}
