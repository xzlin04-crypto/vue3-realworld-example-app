# === 阶段 1: 编译打包 ===
FROM node:23-alpine AS build-stage
WORKDIR /app
# 复制依赖文件
COPY package*.json ./
# 如果项目使用 pnpm，请取消下面两行的注释；如果是普通 npm，直接用下面的 npm install
# RUN npm install -g pnpm
# RUN pnpm install
RUN npm install
# 复制所有源码并打包
COPY . .
RUN npm run build

# === 阶段 2: 生产运行 (使用轻量级 Nginx) ===
FROM nginx:alpine
# 将阶段 1 编译出来的 dist 文件夹，复制到 Nginx 的默认静态资源目录
COPY --from=build-stage /app/dist /usr/share/nginx/html
# 暴露 Nginx 默认的 80 端口
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]