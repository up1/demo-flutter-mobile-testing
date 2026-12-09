# Demo Flutter + Mobile testing

## Initial Flutter project
```
$flutter create demo_app
$cd demo_app
$flutter run
$flutter test
$flutter analyze

$flutter devices
$flutter run -d <device_id>
```

## Working with [MobileWright](https://mobilewright.dev/)
```
$npx mobilewright doctor
```

## Development
```
/flutter-dev develop app that use reqirement from file @file:login-frontend.md

don't call real api/backend, try to mock in app

develop code in folder @file:demo_app
```

## Setup [MobileWright MCP](https://github.com/mobile-next/mobile-mcp)
```
{
  "servers": {
    "mobile-mcp": {
      "command": "npx",
      "args": [
        "@mobilenext/mobile-mcp@latest"
      ]
    }
  }
}
```

or install from cli
```
$npx skills add mobile-next/mobilewright-skill
```

Run test with MobileWright MCP
```
Run test on ios simulator with MobileWright MCP follow steps in file @input/testcase.md

Build project in folder @file:demo_app
```


## MobileWright Skills
* https://github.com/mobile-next/mobilewright-skill
