# Night Sky

Night Sky is a lightweight UIKit view that renders a dynamic night sky.
It combines a gradient background, randomly twinkling stars, and an occasional shooting star using Core Animation.

## Demo

![demo gif](/Resources/image2.gif)
![Screen Shot](/Resources/image.png)

## How It Works

- **Gradient Layer** — Creates the smooth night-sky background.
- **CAEmitterLayer** — Renders two layers of small and medium stars.
- **CAEmitterCell** — Controls each star’s fade-in/fade-out and scale.
- **Shooting Star** — A separate emitter with diagonal movement.
- **Performance** — Pure Core Animation; runs on GPU with minimal CPU overhead.
