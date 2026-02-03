// Finder Sidebar Tool
// Adds or removes items from the Finder sidebar favorites
// Author: Yuzhou "Joe" Mo (@yuzhoumo)
// License: GNU GPLv3
//
// Build: clang -framework Foundation -framework CoreServices -O2 -o sidebar sidebar.m
// Usage: ./sidebar add <name> <url>
//        ./sidebar remove <name>
//
// Examples:
//   ./sidebar add home "file://${HOME}"
//   ./sidebar add Desktop "file://${HOME}/Desktop"
//   ./sidebar add Downloads "file://${HOME}/Downloads"
//   ./sidebar add Applications file:///Applications
//   ./sidebar add AirDrop nwnode://domain-AirDrop
//   ./sidebar remove Recents
//   ./sidebar remove Documents

#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

int sidebar_add(NSString *name, NSURL *uri) {
    LSSharedFileListRef sflRef = LSSharedFileListCreate(kCFAllocatorDefault,
        kLSSharedFileListFavoriteItems, NULL);
    if (!sflRef) return 1;
    LSSharedFileListInsertItemURL(sflRef, kLSSharedFileListItemLast,
        (__bridge CFStringRef)name, NULL, (__bridge CFURLRef)uri, NULL, NULL);
    CFRelease(sflRef);
    return 0;
}

int sidebar_remove_from_list(NSString *name, CFStringRef listType) {
    LSSharedFileListRef sflRef = LSSharedFileListCreate(kCFAllocatorDefault, listType, NULL);
    if (!sflRef) return 1;
    UInt32 seed;
    NSArray *list = CFBridgingRelease(LSSharedFileListCopySnapshot(sflRef, &seed));
    for (id obj in list) {
        LSSharedFileListItemRef item = (__bridge LSSharedFileListItemRef)obj;
        CFStringRef nameRef = LSSharedFileListItemCopyDisplayName(item);
        if (nameRef && CFStringCompare(nameRef, (__bridge CFStringRef)name, 0) == 0) {
            LSSharedFileListItemRemove(sflRef, item);
            CFRelease(nameRef);
            CFRelease(sflRef);
            return 0;
        }
        if (nameRef) CFRelease(nameRef);
    }
    CFRelease(sflRef);
    return 1;
}

int sidebar_remove(NSString *name) {
    // Try removing from Favorites section
    if (sidebar_remove_from_list(name, kLSSharedFileListFavoriteItems) == 0) {
        return 0;
    }
    // Try removing from Favorite Volumes (for mounted drives)
    if (sidebar_remove_from_list(name, kLSSharedFileListFavoriteVolumes) == 0) {
        return 0;
    }
    return 1;
}

#pragma clang diagnostic pop

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc < 2) {
            fprintf(stderr, "Usage: %s <add|remove> <name> [url]\n", argv[0]);
            fprintf(stderr, "  add <name> <url>  - Add item to sidebar\n");
            fprintf(stderr, "  remove <name>     - Remove item from sidebar\n");
            return 1;
        }
        NSString *cmd = [NSString stringWithUTF8String:argv[1]];
        if ([cmd isEqualToString:@"add"] && argc >= 4) {
            return sidebar_add([NSString stringWithUTF8String:argv[2]],
                [NSURL URLWithString:[NSString stringWithUTF8String:argv[3]]]);
        }
        if ([cmd isEqualToString:@"remove"] && argc >= 3) {
            return sidebar_remove([NSString stringWithUTF8String:argv[2]]);
        }
        fprintf(stderr, "Invalid command or missing arguments\n");
        return 1;
    }
}
