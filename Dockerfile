FROM ruby:4.1-slim

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
    build-essential \
    libxml2-dev \
    libxslt1-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile .ruby-version ./

RUN bundle install --jobs 4 --retry 3

COPY . .

RUN mkdir -p contacts/letters

EXPOSE 4567

CMD ["ruby", "app.rb", "-o", "0.0.0.0"]
