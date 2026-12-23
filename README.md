# 🐳 Containerize a React app

	The goal of this project is to see how to use docker to both build and serve a react app

=> The following text is how I made it step by step

## Setting up react app

First I encountered an issue while trying the basic command:
```sh
npx create-react-app --tempate typescript
```

**The cause** : *My file C:/Users/everv/.npmrc* contains "allow-script=azure-fonction-core-tools". npx transmits this setting at installation that's runned by create-react-app and npm refuses the project

**The solution** : 
```sh
$env:NPM_CONFIG_USERCONFIG = "$env:TEMP\empty.npmrc"

npx create-react-app --template typescript .
```

## Building and Serving the react app
	In this section how we can build our react app, what is the output of this process and how we can serve this locally by using a server that is not our webpack development server

As we can see when doing npm start, it says *To create a production build, use npm run build*

So we can run our build by :
```sh
npm run build
```
=> this creates a build folder inwhich there's all the file needed for our build, 
=> This is a set of static files that we can use to run our server

```sh
npm http-server@14.1.1 build
```
	This will allow us to run our serve locally but it's static file not as the dev so to get the updated project just run npm run build and initialize the server once again

## Creating a Dockerfile

Now let's create the dockerfile and .dockerignore

```dockerfile
# 1. Build our production bundle
FROM node:22-alpine

WORKDIR /app

COPY package*.json .
RUN npm ci

COPY . .
RUN npm run build

# 2. Serve the bundle with a http server
```


```.dockerignore
node_modules
build
```

Now we can build our image and check if the react app has been built properly

```sh
docker build -t react-app:alpine .
```

**Problem** : On my computer, Node 24 with npm 11 has created package-lock.json, in the container we're using node22 that uses npm 10 so it reads differently and looking for a missing file

**Solution** : using the node:24-alpine


Now we'll do the second part, serve the bundle with http server

```Dockerfile
# 1. Build our production bundle
FROM node:24-alpine AS build

WORKDIR /app

COPY package*.json .
RUN npm ci

COPY . .
RUN npm run build

# 2. Serve the bundle with a http server
FROM nginx:1.27.0

COPY --from=build /app/build /usr/share/nginx/html

```

Let's build it and run again

```sh
docker build -t react-app:nginx .

docker run -d -p 9000:80 react-app:nginx
```

Project Done
