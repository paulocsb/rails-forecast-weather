# README

Demo Rails 8 app that fetches and caches weather forecasts using the Open-Meteo API.

## Stack

- Rails 8, Ruby 3.2+
- TailwindCSS
- Geocoder (Nominatim) + Open-Meteo API
- Caching: memory store (dev), Redis
- Tests: Minitest + WebMock

## Overview

- **Controllers**: Handle request validation and service delegation.
- **WeatherService**: centralizes orchestration and caching.
- **GeocodingService**: Address → geolocation + metadata
- **ForecastService**: Latitude/longitude → forecast hash
- **UI**: Tailwind + search form + dynamic cache badge.

## Specs

- Accepts a **free-form address**
- Geocodes to **ZIP/Postal + lat/lon**
- Fetches **current temperature**, **daily high/low**, and **weather forecast**
- **Caches** results per ZIP (or latitude/longitude fallback) for **30 minutes**, with a “Cached” indicator in UI
- UI using **TailwindCSS**
- **Unit tests (Minitest)**, **WebMock stubs**

## Run

```bash
# Clone the repo
git clone git@github.com:paulocsb/rails-forecast-weather.git

# Install packages + setup
bin/setup

# Start the server
bin/rails s
```

## Tests

```bash
bin/rails test
```
