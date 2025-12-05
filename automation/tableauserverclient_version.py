import tableauserverclient as TSC

server = TSC.Server("https://tableau.prod-us-west-2.data.wexapps.com", use_server_version=True)
# Or, if you need to configure other options before making calls:
# server = TSC.Server('http://SERVER_URL')
# server.use_server_version()

# After signing in, you can access the version:
server.auth.sign_in(tableau_auth)
print(server.version)

