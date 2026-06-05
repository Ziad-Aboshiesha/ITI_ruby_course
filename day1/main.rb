class Book
  attr_accessor :title, :author, :isbn

  def initialize(title, author, isbn)
    @title = title
    @author = author
    @isbn = isbn
  end

  def to_s
    "#{title}|#{author}|#{isbn}"
  end
  
end


class Inventory
  FILE_NAME = "data.txt"

  def initialize
    @books = []
    load_books
  end

  def add_book(book)
    @books << book
    save_books
  end

  def remove_book(isbn)
    @books.each do |book|
      if book.isbn == isbn
        @books.delete(book)
        break
      end
    end
    save_books
  end

  def list_books
    @books.each do |book|
      puts "Name : #{book.title} , Author : #{book.author}, ISBN : #{book.isbn}"
      
    end
  end
  
  private

  def load_books
    
    File.readlines(FILE_NAME).each do |line|
      title, author, isbn = line.split("|")
      @books << Book.new(title, author, isbn)
    end
  end

  def save_books
    File.open(FILE_NAME, "w") do |file|
      @books.each { |book| file.puts book }
    end
  end
end

inventory = Inventory.new

inventory.add_book(Book.new("first book", "first author", "111"))
inventory.add_book(Book.new("second book", "second author", "222"))

inventory.remove_book("222")

inventory.list_books
    


