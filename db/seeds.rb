# db/seeds.rb — datos de prueba para desarrollo
puts "Limpiando BD..."
Task.destroy_all
Project.destroy_all
User.destroy_all

puts "Creando usuarios..."
alice = User.create!(
  name:                  "Alice Gómez",
  email:                 "alice@example.com",
  password:              "password123",
  password_confirmation: "password123"
)

bob = User.create!(
  name:                  "Bob Torres",
  email:                 "bob@example.com",
  password:              "password123",
  password_confirmation: "password123"
)

puts "Creando proyectos..."
p1 = alice.projects.create!(name: "Portal web", description: "Rediseño del sitio corporativo")
p2 = alice.projects.create!(name: "App móvil",  description: "Versión iOS/Android del sistema")

puts "Creando tareas..."
p1.tasks.create!(title: "Definir paleta de colores",  status: :completed, assigned_user: alice)
p1.tasks.create!(title: "Diseñar wireframes",          status: :in_progress, assigned_user: bob, due_date: 7.days.from_now)
p1.tasks.create!(title: "Implementar navbar",          status: :pending, due_date: 14.days.from_now)

p2.tasks.create!(title: "Configurar proyecto Flutter", status: :completed, assigned_user: bob)
p2.tasks.create!(title: "Pantalla de login",           status: :in_progress, assigned_user: alice)

puts "Listo — #{User.count} usuarios, #{Project.count} proyectos, #{Task.count} tareas"
