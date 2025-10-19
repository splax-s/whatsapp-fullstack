defmodule WhatsappBackend.MediaTest do
  use WhatsappBackend.DataCase

  import Mox

  alias WhatsappBackend.Media
  alias WhatsappBackend.Users.User

  setup :verify_on_exit!

  setup do
    user = %User{id: Ecto.UUID.generate(), email: "test@example.com", username: "tester"}
    {:ok, user: user}
  end

  test "uploads media via storage adapter", %{user: user} do
    path = Path.join(System.tmp_dir!(), "sample.txt")
    File.write!(path, "hello world")
    on_exit(fn -> File.rm(path) end)

    upload = %{
      path: path,
      filename: "sample.txt",
      content_type: "text/plain"
    }

    expect(WhatsappBackend.Media.StorageMock, :put, fn _binary, key, opts ->
      assert Keyword.fetch!(opts, :bucket)
      assert String.contains?(key, user.id)
      {:ok, %{}}
    end)

    expect(WhatsappBackend.Media.StorageMock, :signed_url, fn _key ->
      {:ok, "https://example.com/signed"}
    end)

    assert {:ok, %{url: "https://example.com/signed", key: key}} = Media.upload_media(user, upload, chat_id: "chat:1")
    assert String.contains?(key, "chat:1")
  end
end
