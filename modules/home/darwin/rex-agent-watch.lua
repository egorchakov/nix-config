local cli, endpoint = rex.args.cli, rex.args.endpoint
local children = {}

-- Keep children scoped to the top-level script so Rex stops them on exit.
local function reconcile(commands)
	for id, child in pairs(children) do
		if not commands[id] then
			if child:running() then
				child:kill()
			end
			children[id] = nil
		elseif not child:running() then
			-- A clean forward exit can mean another client took over the session.
			if not child:wait().ok or not endpoint then
				children[id] = nil
			end
		end
	end

	for id, command in pairs(commands) do
		if not children[id] then
			children[id] = assert(rex.exec.start(command, {
				stderr = function(message)
					io.stderr:write(id, ": ", message)
				end,
			}))
		end
	end
end

if endpoint then
	while true do
		local commands = {}
		local sessions = assert(rex.call("session.list"))
		for _, session in ipairs(sessions.sessions or {}) do
			local id = session.session_id
			commands[id] = { cli, "-S", endpoint, "forward", "ssh-agent", "--session", id }
		end
		reconcile(commands)
		rex.wait("session_created", {}, 10)
	end
end

while true do
	local app
	local clients = assert(rex.call("client.list", { kinds = { "app" } }))
	for _, client in ipairs(clients.clients or {}) do
		if
			client.principal.kind == "peer"
			and client.info.name == "Rex"
			and client.info.platform == "macos"
			and client.connection_state == "connected"
		then
			app = client.client_id
			break
		end
	end

	local commands = {}
	if app then
		for host, server in pairs(rex.args.servers) do
			commands[host] = { cli, "-S", server, "do", "--all", rex.args.script, "endpoint=" .. server, "cli=" .. cli }
		end
	end
	reconcile(commands)
	if app then
		rex.wait("client_left", { client_id = app }, 5)
	else
		rex.wait("client_joined", {}, 5)
	end
end
