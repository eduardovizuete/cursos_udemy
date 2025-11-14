# Secccion 3 Lección "Otras Estructuras de Datos"

## Codigo fuente

    ```c++
    void otherStructureDatas() {



        struct PERSON {  //typedef

            int age;

            float hight;

        };



        PERSON dad;

        dad.age = 75;

        dad.hight = 1.89;

       

    cout << endl << "Age of dad: " << dad.age << "\nHight of dad " << dad.hight << endl;



        union PERSON_u {

            int age;

            float hight;

        };



        PERSON_u mum;

        mum.age = 65;

        mum.hight = 1.67;



        cout << endl << "Age of mum: " << mum.age << "\nHight of mum " << mum.hight << endl;

        cout << endl << "Size of dad(struct): " << sizeof(dad) << "\nSize of mum(union): " << sizeof(mum);



        enum days { sunday = 1, monday, tueday, wednesday, thursday, friday, saturday };

        enum days today = monday;

        enum review { verybad = 1, bad, normal, good, excelent };

        enum review course = excelent;

        //cout << endl << monday;

        cout << endl << endl << course << " stars!";

    }

    ```