defmodule WhatsappBackendWeb.Router do
  use WhatsappBackendWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :auth do
    plug WhatsappBackend.Auth.Pipeline
  end

  pipeline :admin_auth do
    plug WhatsappBackend.Admin.Pipeline
  end

  scope "/api", WhatsappBackendWeb do
    pipe_through :api

    post "/auth/register", AuthController, :register
    post "/auth/login", AuthController, :login
    post "/auth/refresh", AuthController, :refresh
  end

  scope "/api", WhatsappBackendWeb do
    pipe_through [:api, :auth]

    get "/users/me", UserController, :me
    put "/users/profile", UserController, :update_profile
    get "/users/contacts", UserController, :contacts
    post "/users/block", UserController, :block
    post "/users/unblock", UserController, :unblock
    get "/users/sessions", SessionController, :index
    delete "/users/sessions/:id", SessionController, :delete
    delete "/users/sessions", SessionController, :delete_all

    get "/presence/online", PresenceController, :online

    post "/groups", GroupController, :create
    get "/groups", GroupController, :index
    post "/groups/:id/members", GroupController, :add_member
    delete "/groups/:id/members/:user_id", GroupController, :remove_member

    get "/chats/search", ChatController, :search
  get "/chats/starred", ChatController, :starred
  get "/chats/pins", ChatController, :pins
    get "/chats/:chat_id/messages", ChatController, :history
    post "/chats/:chat_id/messages", ChatController, :send
    post "/chats/:chat_id/read", ChatController, :mark_read
    post "/chats/:chat_id/messages/:message_id/react", ChatController, :react
    delete "/chats/:chat_id/messages/:message_id/react", ChatController, :remove_reaction
    post "/chats/:chat_id/messages/:message_id/star", ChatController, :star
    delete "/chats/:chat_id/messages/:message_id/star", ChatController, :unstar
    post "/chats/:chat_id/pin", ChatController, :pin
    delete "/chats/:chat_id/pin", ChatController, :unpin
    get "/chats/:chat_id/reactions", ChatController, :reactions

    post "/media", MediaController, :upload
    get "/media/:key", MediaController, :signed_url
  end

  scope "/api/admin", WhatsappBackendWeb do
    pipe_through [:api]

    post "/login", AdminAuthController, :login
  end

  scope "/api/admin", WhatsappBackendWeb do
    pipe_through [:api, :admin_auth]

    get "/dashboard", AdminDashboardController, :dashboard
    post "/broadcast", AdminDashboardController, :broadcast
    post "/ban", AdminDashboardController, :ban_user
    post "/messages/flag", AdminDashboardController, :flag_message
    delete "/messages/:id", AdminDashboardController, :delete_message
  end
end
