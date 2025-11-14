# Sección 9: Colas

## Codigo fuente

```c++
Lección "Lógica de una cola"

struct QUEUE {

    char name[15];

    struct QUEUE* prev;

};     

struct QUEUE* CheckOutCounter = NULL;



void callMenuStack() {

    int option;



    do {

        cout << endl << endl << "Manager of stock:" << endl;

        cout << "1 - show products." << endl;

        cout << "2 - add products." << endl;

        cout << "3 - remove products." << endl;

        cout << "4 - exit." << endl;

        cout << "Type the option: ";

        cin >> option;

    } while (option < 0 || option > 4);



    switch (option) {

    case 1: showStack(); break;

    case 2: addElementStack(); break;

    case 3: removeElementStack(); break;

    case 4: break;

    }

}

Lección "Implementación en código de una cola (insercion y recorrido de elementos)"

void showQueue() {

    cout << endl << "Customers on CheckOutCounter: " << endl;

    struct QUEUE *aux = CheckOutCounter;



    for (int i = 1; aux; i++) {

        cout << "Position : " << i << ": " << aux->name <<endl;

        aux = aux->prev;

    }

    callMenuQueue();

}



void addElementQueue() {

    struct QUEUE client;

    cout << "Type the name of the new client in the queue: ";

    cin >> client.name;

    client.prev = NULL;



    if (CheckOutCounter == NULL)CheckOutCounter = &client;

    else {

        struct QUEUE* aux = CheckOutCounter;

        while (aux->prev != NULL) aux = aux->prev;

        aux->prev = &client;

    }

    callMenuQueue();

}



Lección "Eliminar elemento y RETO"

void removeElementQueue() {

    if (CheckOutCounter) {

        cout << "Customer named: " << CheckOutCounter->name << " was served." << endl;



        struct QUEUE* aux = new QUEUE[1];

        aux = CheckOutCounter;

        CheckOutCounter = CheckOutCounter->prev;

        aux->prev = NULL;



        aux = NULL;

        delete[] aux;

    }

    callMenuQueue();

}
```

## Tarea

Crea un array dinamico de tantos elementos como cajas indique el usuario que existan en el supermercado

Cada posicion debe contener un puntero que sera el inicio de la cola que administrara los clientes que estan esperando a ser atendidos en cada caja de cobro

Seguidamente reorganiza el codigo simplemente consultado en que caja se hara cada operación (un nuevo cliente en la cola, o un nuevo cliente atendido). Al momento de mostrar el estado de cada cola pregunta cuál especificamente se desea mostrar, o dar la opcion de mostrarlas todas.



Tan solo hay que hacer algunos pequeños retoques, pero todo lo importante ya lo tienes!!

Indica en qué lenguaje lo has desarrollado y comparte el código. Si te resulta demasiado complejo hacer el código puedes compartir el ejercicio resuelto en pseudocódigo

Te indicaré los pasos que habría que seguir, pero dejo el desarrollo del código a tu cargo. Creeme, eso es lo que te hará crecer



1- hay que declarar de forma global un puntero de tipo struct queue que sera el array dinamico donde estaran los punteros de cada cola



2- en la funcion donde se origine la ejecucion se pregunta cuantas colas tiene el supermercado y entnces invocar a la funcion new con el valor dado por el usuario asignando tal resultado a la variable global indicada en el punto 1 que servirá de array. Cada uno de tales punteros hay que ponerlos en NULL



3- en las funciones de insertar y borrar hay que añadirles un parametro que indicara el numero de la cola que se este administrando. En tal indice habria que posicionarse para administrar ese puntero especifico



4- en la funcion de mostrar habria que añadir un parametro que indique el numero de cola a mostrar. Si tal parametro es 0 entnces se mostrarían todas las colas de cada posicion del array recorriendo los indices de éste

## Referencias
