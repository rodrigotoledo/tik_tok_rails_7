# db/seeds.rb
require 'faker'

puts "🧹 Limpando banco de dados..."
User.destroy_all
Video.destroy_all
Hashtag.destroy_all

puts "👥 Criando usuários..."
users = []
10.times do |i|
  user = User.create!(
    username: Faker::Internet.unique.username(specifier: 5..10),
    display_name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    password: "password123",
    bio: Faker::Lorem.paragraph(sentence_count: 2),
    follower_count: rand(100..10000),
    following_count: rand(50..500)
  )
  users << user
  puts "✅ Criado usuário: @#{user.username}"
end

# Usuário principal para testes
main_user = User.create!(
  username: "tiktokuser",
  display_name: "TikTok User",
  email: "user@tiktok.com",
  password: "password123",
  bio: "Criador de conteúdo do TikTok Clone! 🎬"
)

puts "🏷️ Criando hashtags populares..."
hashtags = []
popular_hashtags = [
  "foryou", "fyp", "viral", "trending", "comedy", "dance",
  "music", "prank", "love", "funny", "art", "gaming",
  "food", "travel", "fashion", "beauty", "sports", "animals"
]

popular_hashtags.each do |tag|
  hashtags << Hashtag.find_or_create_by!(name: tag.downcase)
end

puts "🎥 Criando vídeos..."
video_urls = [
  "https://assets.mixkit.co/videos/preview/mixkit-girl-in-neon-sign-1232-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-man-dancing-under-changing-lights-1240-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-group-of-friends-partying-happily-4640-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-womans-feet-splashing-in-the-pool-1261-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-going-down-a-curved-highway-down-a-mountain-41576-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-close-up-of-a-blue-butterfly-1258-large.mp4",
  "https://assets.mixkit.co/videos/preview/mixkit-red-frog-on-a-log-1487-large.mp4"
]

50.times do |i|
  video = Video.create!(
    title: Faker::Lorem.sentence(word_count: 3..8),
    description: "#{Faker::Lorem.paragraph(sentence_count: 1..3)} ##{hashtags.sample(3).map(&:name).join(' #')}",
    user: users.sample,
    video_url: video_urls.sample,
    music: Faker::Music.album,
    likes_count: rand(100..10000),
    comments_count: rand(10..500),
    shares_count: rand(5..200),
    views_count: rand(1000..1000000),
    created_at: rand(1..30).days.ago
  )

  # Adicionar hashtags aleatórias
  video.hashtags << hashtags.sample(rand(1..5))

  # Criar alguns likes
  rand(5..20).times do
    video.likes.create(user: users.sample) rescue nil
  end

  # Criar alguns comentários
  rand(3..15).times do
    video.comments.create(
      user: users.sample,
      body: Faker::Lorem.paragraph(sentence_count: 1..2),
      likes_count: rand(0..50),
      created_at: rand(0..7).days.ago
    )
  end

  puts "🎬 Criado vídeo: #{video.title}"
end

puts "🤝 Criando relações de follow..."
users.each do |user|
  # Cada usuário segue alguns outros
  users_to_follow = users.sample(rand(3..8))
  users_to_follow.each do |user_to_follow|
    next if user == user_to_follow
    user.follow!(user_to_follow)
  end

  # Main user segue todos
  main_user.follow!(user)
end

puts "✨ Seeds criados com sucesso!"
puts "================================="
puts "👤 Usuário para login:"
puts "   Email: user@tiktok.com"
puts "   Senha: password123"
puts "   Username: tiktokuser"
puts "================================="
puts "🚀 Para iniciar: rails server"
puts "🌐 Acesse: http://localhost:3000"
