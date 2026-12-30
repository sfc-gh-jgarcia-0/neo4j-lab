#!/bin/bash
export NEO4J_PASSWORD='ChangeMe-1234'
export NEO4J_LAB_HOME="$HOME/neo4j-lab"      # data and logs live here

mkdir -p "$NEO4J_LAB_HOME/data" "$NEO4J_LAB_HOME/logs"

docker run --rm -d \
  --name neo4j \
  -p 7474:7474 -p 7687:7687 \
  -e NEO4J_AUTH=neo4j/$NEO4J_PASSWORD \
  -e NEO4J_PLUGINS='["graph-data-science"]' \
  -v "$NEO4J_LAB_HOME/data":/data \
  -v "$NEO4J_LAB_HOME/logs":/logs \
  neo4j:latest
