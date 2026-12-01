#import <Foundation/Foundation.h>

static NSString *Text(id value) {
    return [value isKindOfClass:NSString.class] ? value : @"unknown";
}

int main(void) {
    @autoreleasepool {
        NSURL *url = [NSURL URLWithString:@"https://ip.audvy.me/api/json"];
        dispatch_semaphore_t done = dispatch_semaphore_create(0);

        NSURLSessionDataTask *task = [NSURLSession.sharedSession dataTaskWithURL:url
            completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if (error) {
                    NSLog(@"Request failed: %@", error.localizedDescription);
                } else {
                    NSError *jsonError = nil;
                    NSDictionary *info = [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonError];
                    if (jsonError) {
                        NSLog(@"Invalid JSON: %@", jsonError.localizedDescription);
                    } else {
                        NSDictionary *location = info[@"location"];
                        NSLog(@"IP:       %@", info[@"ip"]);
                        NSLog(@"Location: %@, %@", Text(location[@"city"]), Text(location[@"country"]));
                        NSLog(@"ISP:      %@", Text(info[@"network"][@"isp"]));
                    }
                }
                dispatch_semaphore_signal(done);
            }];

        [task resume];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    }
    return 0;
}
