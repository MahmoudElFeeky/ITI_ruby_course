require 'json'

# Book Class
class Book
  attr_accessor :title, :author, :isbn, :count

  def initialize(title, author, isbn, count = 1)
    @title = title
    @author = author
    @isbn = isbn
    @count = count
  end

  # obj to hash
  def to_h
    { title: @title, author: @author, isbn: @isbn, count: @count }
  end
end

# Inventory Class
class Inventory
  FILE_NAME = 'books.json'

  def initialize
    @books = load_books
  end

  # Load books from the JSON file
  def load_books
    return [] unless File.exist?(FILE_NAME)

    begin
      file_content = File.read(FILE_NAME)
      data = JSON.parse(file_content)
      data.map { |b| Book.new(b['title'], b['author'], b['isbn'], b['count']) }
    rescue JSON::ParserError
      []
    end
  end

  def save_books
    data = @books.map(&:to_h)
    File.write(FILE_NAME, JSON.pretty_generate(data))
  end

  # Core & Bonus Features

  def add_book(title, author, isbn)
    # Display message if input is empty
    if title.strip.empty? || author.strip.empty? || isbn.strip.empty?
      puts "--> Error: Title, Author, and ISBN cannot be empty or just spaces."
      return
    end

    # Increase count if duplicate ISBN and update details
    existing_book = @books.find { |b| b.isbn == isbn }
    if existing_book
      existing_book.title = title
      existing_book.author = author
      existing_book.count += 1
      puts "--> Book updated! Count increased to #{existing_book.count}."
    else
      @books << Book.new(title, author, isbn)
      puts "--> New book added successfully!"
    end
    save_books
  end

  def list_books
    if @books.empty?
      puts "--> The inventory is currently empty."
      return
    end
    
    puts "Inventory List"
    @books.each do |b|
      puts "ISBN: #{b.isbn} | Title: '#{b.title}' | Author: '#{b.author}' | Copies: #{b.count}"
    end
  end

  def remove_book(isbn)
    if isbn.strip.empty?
      puts "--> Error: ISBN cannot be empty."
      return
    end

    initial_count = @books.size
    @books.reject! { |b| b.isbn == isbn }

    if @books.size < initial_count
      save_books
      puts "--> Book with ISBN '#{isbn}' removed successfully."
    else
      puts "--> Error: No book found with ISBN '#{isbn}'."
    end
  end

  def sort_books
    if @books.empty?
      puts "--> Inventory is empty. Nothing to sort."
      return
    end

    @books.sort_by! { |b| b.isbn }
    save_books
    puts "--> Books sorted by ISBN successfully!"
    list_books
  end

  def search_books(query, search_by)
    if query.strip.empty?
      puts "--> Error: Search query cannot be empty."
      return
    end

    results = case search_by
      when 'title'
        @books.select { |b| b.title.downcase.include?(query.downcase) }
      when 'author'
        @books.select { |b| b.author.downcase.include?(query.downcase) }
      when 'isbn'
        @books.select { |b| b.isbn == query }
      else
        []
      end

    if results.empty?
      puts "--> No books found matching your query."
    else
      puts "Search Results"
      results.each do |b|
        puts "ISBN: #{b.isbn} | Title: '#{b.title}' | Author: '#{b.author}' | Copies: #{b.count}"
      end
    end
  end
end

# Terminal Interface
inventory = Inventory.new

loop do
  puts "\n=== Library Inventory System ==="
  puts "1. List all books"
  puts "2. Add a new book"
  puts "3. Remove a book by ISBN"
  puts "4. Sort books by ISBN"
  puts "5. Search for a book"
  puts "6. Exit"
  print "Choose an option (1-6): "
  
  choice = gets.chomp

  case choice
  when '1'
    inventory.list_books
  when '2'
    print "Enter Book Title: "
    title = gets.chomp
    print "Enter Book Author: "
    author = gets.chomp
    print "Enter Book ISBN: "
    isbn = gets.chomp
    inventory.add_book(title, author, isbn)
  when '3'
    print "Enter the ISBN of the book to remove: "
    isbn = gets.chomp
    inventory.remove_book(isbn)
  when '4'
    inventory.sort_books
  when '5'
    print "Search by (title / author / isbn): "
    search_by = gets.chomp.downcase
    
    if ['title', 'author', 'isbn'].include?(search_by)
      print "Enter your search query: "
      query = gets.chomp
      inventory.search_books(query, search_by)
    else
      puts "--> Error: Invalid search criteria. Please type 'title', 'author', or 'isbn'."
    end
  when '6'
    puts "Saving changes and exiting... Goodbye!"
    break
  else
    puts "--> Invalid option. Please enter a number between 1 and 6."
  end
end