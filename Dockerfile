FROM tomcat:10.1-jdk17
RUN mkdir -p /tmp/build/WEB-INF/classes && \
    cp -r src/main/webapp/* /tmp/build/ && \
    javac -cp "/usr/local/tomcat/lib/*:src/main/webapp/WEB-INF/lib/*" -d /tmp/build/WEB-INF/classes src/main/java/com/app/*.java && \
    jar -cvf /usr/local/tomcat/webapps/ROOT.war -C /tmp/build . && \
    rm -rf /tmp/build
