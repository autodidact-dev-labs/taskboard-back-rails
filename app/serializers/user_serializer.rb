class UserSerializer
  include JSONAPI::Serializer

  attributes :id, :name, :email, :created_at
  # NUNCA incluir :password_digest aquí
end
