String weatherDescription(int code) {
  switch (code) {
    case 0:
      return "Clear sky";
    case 1:
      return "Mainly clear";
    case 2:
      return "Partly cloudy";
    case 3:
      return "Overcast";
    case 45:
      return "Fog";
    case 48:
      return "Depositing rime fog";
    case 51:
      return "Light drizzle";
    case 53:
      return "Moderate drizzle";
    case 55:
      return "Intense drizzle";
    case 56:
      return "Light freezing drizzle";
    case 57:
      return "Intense freezing drizzle";
    case 61:
      return "Light rain";
    case 63:
      return "Moderate rain";
    case 65:
      return "Intense rain";
    case 66:
      return "Light freezing rain";
    case 67:
      return "Intense freezing rain";
    case 71:
      return "Light snow fall";
    case 73:
      return "Moderate snow fall";
    case 75:
      return "Intense snow fall";
    case 77:
      return "Snow grains";
    case 80:
      return "Light rain showers";
    case 81:
      return "Moderate rain showers";
    case 82:
      return "Intense rain showers";
    case 85:
      return "Light snow showers";
    case 86:
      return "Intense snow showers";
    case 95:
      return "Thunderstorm";
    default:
      return "Unknown";
  }
}
