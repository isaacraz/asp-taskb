
---------task1_context---------

<img width="540" height="44" alt="image" src="https://github.com/user-attachments/assets/903f5dbb-47db-4144-8efb-f120165b8f9f" />

The message prints twice from one print statement even though there is no loop. This is the intended behaviour as it shows set_contet jumps back to the correct point saved by get_context. The counter (x) stops after one jump and keeps its value because set_context only restores the registers and not the memory. 

<img width="483" height="163" alt="image" src="https://github.com/user-attachments/assets/1cc16980-946e-4f61-b5f2-d2edaffa0a0e" />



---------task1_fibers---------

<img width="540" height="44" alt="image" src="https://github.com/user-attachments/assets/c093ac65-81da-4d6b-830e-2001ab78313f" />

foo runs on its own stack. It hands control to goo which also runs in its own stack. Data is not returned to main on either of them.

The main fills in the context for each (rip = function, rip = its personal stack) and jumps into foo, which then jumps into goo.

<img width="506" height="197" alt="image" src="https://github.com/user-attachments/assets/cf4a57d2-5856-42f9-9adb-04fece9b5dcd" />



----------task2scheduler----------

<img width="540" height="61" alt="image" src="https://github.com/user-attachments/assets/f1abb77d-7d95-4757-bbfb-0e29ee885cce" />



<img width="563" height="272" alt="image" src="https://github.com/user-attachments/assets/fd75c6df-71ef-4ffa-b6e6-48f3f88173e6" />


Scheduler runs queued fibres in their spawn order. The fibres end with fiber_exit which returns back to do_it. Then do_it starts the next fiber. Then the program ends normally showing that do_it successfully returns to main once the queue is empty.

<img width="324" height="61" alt="image" src="https://github.com/user-attachments/assets/4da93fea-af4d-43cb-9f8f-1626d533d808" />

fiber 1 is spawned first then fiber 2, even though fiber 2 is created first. It correctly runs based on the spawn order rather than the creation order.


----------task2data---------

<img width="540" height="61" alt="image" src="https://github.com/user-attachments/assets/d64c1c58-f114-4863-95d8-85d286343287" />

fiber 2 prints 11 even though it didn't change the number. Fiber 1 added 1 via the shared pointer from get_data so both are using the same data and processing it correctly. 

<img width="492" height="144" alt="image" src="https://github.com/user-attachments/assets/e036b020-1602-4528-8d0e-d434a66d4e34" />


--------task3yield----------

<img width="540" height="61" alt="image" src="https://github.com/user-attachments/assets/878a8535-3114-4ffc-b862-d5063f70ec18" />

fiber 2 prints between fiber 1s lines showing that fiber one is successfully being paused at yield to let fiber 2 run, then resuming once fiber 2 is done.

<img width="518" height="118" alt="image" src="https://github.com/user-attachments/assets/e5cbb95a-c862-4f56-a224-1d3330c0e4a1" />


---------task3shared---------

<img width="540" height="104" alt="image" src="https://github.com/user-attachments/assets/be32718f-2152-4ddf-a40a-14db2c8b6270" />

Producer and consumer alternate and pass each number through the shred slot. Each fibers loop counter maintains its value across every yield as each has its own stack.

<img width="485" height="329" alt="image" src="https://github.com/user-attachments/assets/c142d8f7-6e46-49c9-8c9d-40eb864011a2" />

Ready stops a number being overwritten before it's taken or being taken multiple times. I is a local variable that is incrementing correctly each yield, showing each fibres stack is preserved while paused. 

---------tests---------

Fibers can't return values so each test fiber logs a letter and the test checks the order is correct. 

<img width="416" height="57" alt="image" src="https://github.com/user-attachments/assets/b2dbbfe7-487a-40e8-aef9-8e7e9a8cc9d5" />

<img width="480" height="226" alt="image" src="https://github.com/user-attachments/assets/d868f523-5cfc-4490-960e-4d4506d8ebb5" />


All 11 unit tests pass. They test what the outputs can't show directly.
it checks: 
  the context feels are in the correct place the assembly expects them to be
  every stack is aligned correctly
  filers are set up with correct functions and data
  thee scheduler handles an empty queue
  filers are able to correctly spwawn other fibers
  get_data returns null when it is supposed to 
  for memory leaks, as testing.allocator will fail a test if the fibers stack isn't freed 
