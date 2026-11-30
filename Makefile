# The Makefile will be the "source of truth" when it comes to which version of
# Kea we are to build. Having it in a single place will make life easier for us
# in the future.
KEA_VERSION="3.3.4"

# These are the build functions, they will in turn call upon the Bash script
# with the correct arguments.
.PHONY: all
all: dhcp4-slim dhcp4 dhcp6-slim dhcp6 dhcp-ddns admin hooks

.PHONY: all-alpine
all-alpine: dhcp4-slim-alpine dhcp4-alpine dhcp6-slim-alpine dhcp6-alpine dhcp-ddns-alpine admin-alpine hooks-alpine

.PHONY: dhcp4-slim
dhcp4-slim:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp4-slim" $(KEA_VERSION)

.PHONY: dhcp4-slim-alpine
dhcp4-slim-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp4-slim" $(KEA_VERSION) "alpine"

.PHONY: dhcp4
dhcp4:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp4" $(KEA_VERSION)

.PHONY: dhcp4-alpine
dhcp4-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp4" $(KEA_VERSION) "alpine"

.PHONY: dhcp6-slim
dhcp6-slim:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp6-slim" $(KEA_VERSION)

.PHONY: dhcp6-slim-alpine
dhcp6-slim-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp6-slim" $(KEA_VERSION) "alpine"

.PHONY: dhcp6
dhcp6:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp6" $(KEA_VERSION)

.PHONY: dhcp6-alpine
dhcp6-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp6" $(KEA_VERSION) "alpine"

.PHONY: dhcp-ddns
dhcp-ddns:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp-ddns" $(KEA_VERSION)

.PHONY: dhcp-ddns-alpine
dhcp-ddns-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "dhcp-ddns" $(KEA_VERSION) "alpine"

.PHONY: admin
admin:
	KEA_BUILD_TYPE=debug ./build.sh "admin" $(KEA_VERSION)

.PHONY: admin-alpine
admin-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "admin" $(KEA_VERSION) "alpine"

.PHONY: hooks
hooks:
	KEA_BUILD_TYPE=debug ./build.sh "hooks" $(KEA_VERSION)

.PHONY: hooks-alpine
hooks-alpine:
	KEA_BUILD_TYPE=debug ./build.sh "hooks" $(KEA_VERSION) "alpine"

.PHONY: release
release:
	@start_time=$$(date +%Y-%m-%dT%H:%M:%S%z) && \
	./build_release.sh $(KEA_VERSION) && \
	printf 'Started build at: %s\nFinished build at: %s\n' \
		"$$start_time" "$$(date +%Y-%m-%dT%H:%M:%S%z)"

# After the dhcp4 target has been executed it is possible to call on this one
# to start the local build. It has a super simple config which will most likely
# work on the default docker bridge network, else you need to tune it.
.PHONY: run4
run4:
	docker run -it --rm \
		-v $(PWD)/examples/simple:/kea/config \
		kea-dhcp4:local \
		-c /kea/config/dhcp4.json

.PHONY: run4-alpine
run4-alpine:
	docker run -it --rm \
		-v $(PWD)/examples/simple:/kea/config \
		kea-dhcp4:local-alpine \
		-c /kea/config/dhcp4.json

# If you have managed to start the run4 target you may see if the DHCP server
# responds by calling this. It should print a detailed response and the logs
# in Kea should move if done correctly.
.PHONY: test4
test4:
	docker run -it --rm \
		jonasal/network-tools:latest \
		nmap --script broadcast-dhcp-discover

.PHONY: push-dev
push-dev:
	docker tag kea-dhcp4:local jonasal/kea-dhcp4:dev
	docker push jonasal/kea-dhcp4:dev
