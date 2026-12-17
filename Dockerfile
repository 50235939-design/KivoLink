FROM tomcat:10.1-jdk17
WORKDIR /app
COPY . .
RUN mkdir -p /tmp/build/WEB-INF/classes && cp -r [Ss]rc/main/webapp/* /tmp/build/ && javac -cp "/usr/local/tomcat/lib/*:[Ss]rc/main/webapp/WEB-INF/lib/*" -d /tmp/build/WEB-INF/classes [Ss]rc/main/java/com/app/*.java && jar -cvf /usr/local/tomcat/webapps/ROOT.war -C /tmp/build . && rm -rf /tmp/build /app
