# Lab: Property Graphs in Neo4j with the Movies Dataset

Run Neo4j locally in Docker, load the standard Movies dataset (`movies.cypher`, in this folder), and explore it with Cypher. Nothing here touches Snowflake.

The dataset: 38 `Movie` nodes, 133 `Person` nodes, and the relationships `ACTED_IN`, `DIRECTED`, `PRODUCED`, `WROTE`, `FOLLOWS`, `REVIEWED`.

## 1. Prerequisites

### 1.1 Homebrew

```bash
brew --version
```

If the command is not found, install Homebrew:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 1.2 A container runtime (choose one)

**Option A: Docker Desktop**

> **License required:** Docker Desktop needs a paid Docker subscription for use in larger organizations (Docker's terms apply; check the current Docker Subscription Service Agreement and your company's policy before installing). If you do not have a license, use Option B (Colima), which is open source.
>
> **Snowflake employees:** Docker Desktop is allowed, but you must request a license first. Submit a "Docker Access Request" on The Lift (go/lift, shortcut go/docker-access). After approval, a Docker Hub tile appears in your SnowBiz Okta (it can take a day or two). Install Docker Desktop, then sign in with your `first.last@snowflake.com` identity through SnowBiz Okta.

```bash
brew install --cask docker
open -a Docker        # wait until the whale icon shows "running"
```

**Option B: Colima + Docker CLI** (no Docker Desktop)

```bash
brew install colima docker
colima start
```

### 1.3 Verify

```bash
docker version
docker run --rm hello-world
```

## 2. Start Neo4j

Based on `docker-start-gds.sh` (Neo4j with the Graph Data Science plugin). The script `startup.sh` in this folder sets the environment variables, creates the data and logs folders, and starts the container.

If desired, edit `startup.sh` and modify the two exported environment variables:

- `NEO4J_PASSWORD`: the password for the `neo4j` user (minimum 8 characters, do not commit it).
- `NEO4J_LAB_HOME`: the folder that holds the database files and logs (default `$HOME/neo4j-lab`).

Then run the script from this folder:

```bash
./startup.sh
```

The script contains:

```bash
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
```

Check that the container is running:

```bash
docker container ps
```

Expected output (the container ID and the times will differ):

```
CONTAINER ID   IMAGE          COMMAND                  CREATED              STATUS              PORTS                                                                                                NAMES
14b16318f49c   neo4j:latest   "tini -g -- /startup…"   About a minute ago   Up About a minute   0.0.0.0:7474->7474/tcp, [::]:7474->7474/tcp, 7473/tcp, 0.0.0.0:7687->7687/tcp, [::]:7687->7687/tcp   neo4j
```

The `NAMES` column must show `neo4j`.

## 3. Connect to Neo4j

Neo4j Browser: <http://localhost:7474> (user `neo4j`, the password above).

![Connect to instance dialog in Neo4j Browser](images/neo4j-connect.png)

Authenticate: enter the user `neo4j` and the password you set in `NEO4J_PASSWORD`, then click **Connect**.

You are now connected to the Neo4j Community Edition.

![Neo4j Browser connected to the Community Edition](images/neo4j-connected.png)

## 4. Navigating the interface

The Neo4j Browser window has four main areas (see the screenshot in section 3).

| Area | Location | What it shows |
|---|---|---|
| Connection bar | Top | The connected **Instance** (`neo4j://localhost:7687`), the active **Database** (`neo4j`) and the signed-in **User** (`neo4j`). Each has a drop-down to switch. |
| Sidebar | Left | The **Database information** panel: counts of **Nodes**, **Relationships** and **Property keys**. All are 0 until data is loaded. The row of icons above it switches the sidebar panel; hover over an icon to see its name. The **Last update** line at the bottom has a refresh button. |
| Query editor | Top of the main area | The `$` prompt where you type Cypher or a `:` command. Click **Run** to execute it. Create more tabs by pressing the `+` next to the tab (for example **Stream**), and delete a tab by pressing the `x` on the tab you want to delete. |
| Result stream | Main area | Each query or command runs in its own frame, newest on top. Use the `...` menu on a frame for more options and the `x` to close it. |

Try these in the **Stream** tab:

1. In the query editor, run `:help` to list the Browser commands.
2. Run `RETURN 'hello neo4j' AS greeting` and review the result frame.
3. Close the `:welcome` frame with its `x`, then run `:welcome` to bring it back.

Try these in a new tab:

1. Click `+` to create a new tab.
2. Double-click the name of the new tab and change it to `Test`.
3. In that tab, write `show database;`
4. Press the **Run** button in the right corner.
5. Close the tab by pressing the `x` on that tab to delete it.

### Video

<video src="videos/Clip1.mp4" controls width="100%"></video>

[Open the video](videos/Clip1.mp4) if it does not play inline.

## 5. Movies dataset

The Movies dataset comes with the Neo4j Community Edition and is used as a tutorial for Cypher, Neo4j's property graph query language. The built-in tutorial is highly recommended, but this lab follows a different guided experience.

### 5.1 Create the Property Graph

1. In the **Stream** tab, select **Try Neo4j with the Movie Graph**.
2. In the **Movie Graph** guide on the left of the editor, go to the second step. It has a frame that starts with a `CREATE CONSTRAINT` command, followed by many other Cypher commands. These commands create the database, including its nodes, relationships and properties.
3. Hover the pointer over that frame. Two options appear. Select **Edit in Cypher editor**. All the commands are added to the editor in the **Stream** tab.
4. Press **Run** on the right. The database is created.
5. Close the **Movie Graph** guide.

### 5.2 The Movies Property Graph walkthrough

1. In the **Database information** section on the left, the nodes, relationships and properties are now color-coded.
2. Under **Nodes**, select the `*`. A result frame opens in the **Stream** tab. It shows a subset of 25 nodes, colored by label: `Movie` and `Person`. The command used is at the top of the frame:

   ```cypher
   MATCH (n) RETURN n LIMIT 25;
   ```

3. View the data in different formats: **Graph**, **Table** or **Raw**. In the graph view you can zoom in and out.
4. Double-click a node. The graph brings in the other nodes and relationships related to the selected node.
5. Explore, and when you are done, select the `x` on the frame to close it.
6. Repeat for the other items in **Database information**: select the `*` under **Relationships**, and select each of the **Property keys**, and explore the results.

### Video

<video src="videos/Clip2.mp4" controls width="100%"></video>

[Open the video](videos/Clip2.mp4) if it does not play inline.

## 6. Some queries

In this section, we will run some commands to showcase how Cypher enables querying the data using the nodes and their relationships. While this is possible in relational databases, it is significantly more complex than using a graph language. Knowledge graphs, and ontologies, leverage property graphs and their query languages.

### 6.1 Who's Tom Hanks?

![Tom Hanks](images/tom-hanks.jpg)

*Photo: Wikimedia Commons, via [Wikipedia](https://en.wikipedia.org/wiki/Tom_Hanks).*

Thomas Jeffrey Hanks (born 1956) is an American actor and filmmaker. Known for both his comedic and dramatic roles, he is one of the most popular and recognizable film stars worldwide, and is regarded as an American cultural icon. In 2020, he was ranked as the fourth-highest-grossing American film actor of all time.

His contribution to the movie industry has been recognized with two Academy Awards, seven Emmy Awards and four Golden Globe Awards, plus nominations for five BAFTAs and a Tony Award. He received the AFI Life Achievement Award in 2002, the Kennedy Center Honor in 2014, the Presidential Medal of Freedom in 2016 and the Golden Globe Cecil B. DeMille Award in 2020.

Source: [Wikipedia](https://en.wikipedia.org/wiki/Tom_Hanks).

#### 6.1.1 Find Tom Hanks in the graph

Open a new tab by clicking `+`, and run this query there. It finds the `Person` node whose `name` property is `Tom Hanks`:

```cypher
MATCH (tom:Person {name: "Tom Hanks"}) RETURN tom;
```

Select the node in the graph view to see its properties (`name` and `born`).

### 6.2 What movies was Tom an actor on?

Open a new tab by clicking `+`, and run this query there. It follows the `ACTED_IN` relationships from the `Tom Hanks` node to the `Movie` nodes:

```cypher
MATCH (tom:Person {name: "Tom Hanks"})-[:ACTED_IN]->(movie:Movie)
RETURN tom, movie;
```

The graph shows Tom Hanks connected to 12 movies. Switch to **Table** to see the movie properties (`title`, `released`, `tagline`).

### 6.3 Tom and all his co-stars in the movie "The Green Mile"

Open a new tab by clicking `+`, and run this query there. It starts at Tom Hanks, follows his `ACTED_IN` relationship to `The Green Mile`, and then follows the `ACTED_IN` relationships from the movie back to the other actors (Tom -> The Green Mile <- other actors):

```cypher
MATCH (tom:Person {name: "Tom Hanks"})-[:ACTED_IN]->(movie:Movie {title: "The Green Mile"})<-[:ACTED_IN]-(costar:Person)
RETURN tom, movie, costar;
```

The graph shows Tom Hanks on one side, the movie in the middle, and his 7 co-stars on the other side. Switch to **Table** to see each co-star's `name` and `born`. Double-click on the movie node and see the nodes and their relationships.

### 6.4 Movies starred or directed by Tom Hanks

Open a new tab by clicking `+`, and run this query there. The `|` in the relationship pattern matches either an `ACTED_IN` or a `DIRECTED` relationship from Tom Hanks to a movie:

```cypher
MATCH (tom:Person {name: "Tom Hanks"})-[r:ACTED_IN|DIRECTED]->(movie:Movie)
RETURN tom, movie,type(r);
```

The query also returns the relationship type with `type(r)`. Switch to **Table** to see one row per relationship: 13 rows (12 `ACTED_IN` and 1 `DIRECTED`), based on the Snowflake copy of the data. The movie Tom directed appears twice, once for each relationship.

### 6.5 Six Degrees of Kevin Bacon

You may have heard of the concept that any two people on Earth are six or fewer connections apart. In Hollywood, this is said to be true for Kevin Bacon and any other actor.

Open a new tab by clicking `+`, and run this query there. It shows all movies and people up to six hops away from Kevin Bacon:

```cypher
MATCH (:Person {name:"Kevin Bacon"})-[*1..6]-(n)
RETURN DISTINCT n
```

But is it true that every actor is really connected to Kevin Bacon? Cypher has a built-in algorithm for this: `shortestPath`. In a new tab, run:

```cypher
MATCH path=shortestPath(
  (:Person {name:"Kevin Bacon"})-[*]-(:Person {name:"Meg Ryan"})
)
RETURN path, length(path) / 2 as distance
```

Change Meg Ryan to any other actor in the dataset and see if you can find one farther away than six hops.

### Video

<video src="videos/Clip3.mp4" controls width="100%"></video>

[Open the video](videos/Clip3.mp4) if it does not play inline.

## 7. Ask CoCo

CoCo (Cortex Code) can interact with the Neo4j database. You can use the CoCo CLI, CoCo Desktop or CoCo in VS Code.

### 7.1 Connect CoCo to Neo4j

Tell CoCo to read the `startup.sh` file from the directory where the lab is installed, and to connect to Neo4j using its HTTP API with `curl` (not `docker` commands). For example:

```
Read the file startup.sh in <lab directory> to learn how to connect to the Neo4j database. Use the Neo4j HTTP API with curl to run Cypher commands, and do not use docker commands.
```

Replace `<lab directory>` with the full path of the `neo4j-lab` folder on your machine. The script contains the Neo4j password (`NEO4J_PASSWORD`) and the ports, which CoCo needs to connect. CoCo sends each Cypher command with `curl` to the HTTP API endpoint, using the `neo4j` user and that password:

```
http://localhost:7474/db/neo4j/tx/commit
```

For the sections below, give CoCo the prompt in each section. Every prompt asks CoCo to display the Cypher command it used, so you can compare it with the query in the matching part of section 6.

### 7.2 Find Tom Hanks in the graph

Matches section 6.1.1.

```
In the Neo4j database, find the Person node whose name is "Tom Hanks" and show its properties. Display the Cypher command you used.
```

### 7.3 What movies was Tom an actor on?

Matches section 6.2.

```
In the Neo4j database, list the movies that Tom Hanks acted in. Display the Cypher command you used.
```

### 7.4 Tom and all his co-stars in the movie "The Green Mile"

Matches section 6.3.

```
In the Neo4j database, show Tom Hanks, the movie "The Green Mile" and all of Tom Hanks's co-stars in that movie (Tom -> The Green Mile <- other actors). Display the Cypher command you used.
```

### 7.5 Movies starred or directed by Tom Hanks

Matches section 6.4.

```
In the Neo4j database, list the movies that Tom Hanks acted in or directed, and show the relationship type (ACTED_IN or DIRECTED) for each. Display the Cypher command you used.
```

### 7.6 Six Degrees of Kevin Bacon

Matches section 6.5. Run the two prompts in order.

```
In the Neo4j database, show all the movies and people up to six hops away from Kevin Bacon, without duplicates. Display the Cypher command you used.
```

```
In the Neo4j database, use the shortest path algorithm to find how Kevin Bacon is connected to Meg Ryan, and show the distance (the path length divided by 2). Display the Cypher command you used.
```

Change Meg Ryan to any other actor in the dataset and see if you can find one farther away than six hops.

## 8. Clean-up

Follow these steps to remove the demo from your machine.

1. Stop the Neo4j container. The container was started with `--rm`, so stopping it also removes it:

   ```bash
   docker stop neo4j
   ```

2. Confirm the container is gone. `neo4j` must not be listed:

   ```bash
   docker container ps -a
   ```

3. Delete the database files and logs. `startup.sh` sets `NEO4J_LAB_HOME` only while it runs, so set it again to the value you used (default `$HOME/neo4j-lab`). This permanently deletes the Movies graph:

   ```bash
   export NEO4J_LAB_HOME="$HOME/neo4j-lab"
   rm -rf "$NEO4J_LAB_HOME/data" "$NEO4J_LAB_HOME/logs"
   ```

4. Optional: remove the Neo4j Docker image to free disk space:

   ```bash
   docker rmi neo4j:latest
   ```

5. Optional: if you used Colima instead of Docker Desktop, stop it. If you used Docker Desktop, quit it from its menu:

   ```bash
   colima stop
   ```

6. Optional: unset the password variable from your terminal session:

   ```bash
   unset NEO4J_PASSWORD
   ```

## 9. Reset the Neo4j database

To reset the database and start from scratch, delete the content of the `data` and `logs` directories in `NEO4J_LAB_HOME` (default `$HOME/neo4j-lab`). This permanently deletes the Movies graph.

1. Stop the container if it is running:

   ```bash
   docker stop neo4j
   ```

2. Delete the content of the directories, either by running the `rm -r` command:

   ```bash
   export NEO4J_LAB_HOME="$HOME/neo4j-lab"
   rm -r "$NEO4J_LAB_HOME/data/"* "$NEO4J_LAB_HOME/logs/"*
   ```

   This command assumes the default location. If you changed `NEO4J_LAB_HOME` in `startup.sh`, modify the `export` line (or the `rm` command) to use your location.

   Or ask CoCo:

   ```
   Delete the content of the data and logs directories in <NEO4J_LAB_HOME>, without deleting the directories themselves.
   ```

   Replace `<NEO4J_LAB_HOME>` with the folder you used (default `$HOME/neo4j-lab`).

3. Start Neo4j again with `./startup.sh` (section 2) and recreate the Movies graph (section 5.1).
