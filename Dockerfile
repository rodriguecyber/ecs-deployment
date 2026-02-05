FROM ubuntu:22.04
ENV PORT = 5000
RUN npm install
COPY . .

WORKDIR /

EXPOSE 5000

CMD ["npm start"]