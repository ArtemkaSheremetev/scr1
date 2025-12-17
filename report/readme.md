# Отчет о лабораторной работе №3

## Цель работы
Познакомиться с архитектурой пайплайна SCR1. Доработать тестбенч для вывода информации об микроархитектурном состоянии и состоянии конвеера при выполении определенной команды.

## Ход работы

Необходимо проанализировать работу команды `sll` в пайплайне процессора. Доработать тестовое окружение таким образом, чтобы при выполнении команды `sll` в терминал выводилось сообщение "detected Left Shift" и текущее значение PC.

### Конфигурация тестов

Сначала отредактируем список тестов, которые должны запускаться в файле `rv32_tests.inc`:

```
ARCH_lowercase = $(shell echo $(ARCH) | tr A-Z a-z)

rv32_isa_tests += isa/rv32ui/sll.S          
```

Для запуска тестов с формированием временной диаграммы воспользуемся следующей командой:

```
make run_verilator_wf TARGETS="riscv_isa" TRACE=1
```

### Просмотр временной диаграммы 

С помощью программы `GTKWave` просмотрим сгенерированную временную диаграмму `simx.vcd`. Выведем сигналы:
* `clk` - тактовый импульс
* `curr_pc` - текущее значение счетчика команд, соответствует стадии Execution
* набор сигналов для Instruction Fetch:
  * `imem_req` - запрос от процессора в память инструкций
  * `imem_addr` - адрес запроса памяти инструкций
  * `imem_resp` - ответ памяти инструкций
  * `imem_rdata` - данные чтения памяти инструкций

, а также другие сигналы, отражающие работу пайплайна на стадии Execute. Будем смотреть выполнение инструкции  `2b0:  0020e1b3  or  gp,ra,sp`.

![alt text](image.png)

Как можно увидеть, сначала загружается инструкция из памяти, затем через несколько тактов она исполняется, и результат можно увидеть по адресу регистра `x3`. 

### Несинтезируемый блок

Далее переходим в директорию `src/tb/` и создаем несинтезируемый блок, который будет нам выводить информацию о PC каждый раз, когда из памяти грузится инструкция `sll`. Блок будет иметь следующий вид:

```
module scr1_tb_sll_cmd();

logic SLL_DETECT;

always_ff @(posedge scr1_top_tb_ahb.i_top.i_imem_ahb.clk) begin
    if (SLL_DETECT) 
        $display("Detect Left Shift | PC = %h", i_top.i_core_top.i_pipe_top.curr_pc);
end


assign SLL_DETECT = (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_resp == 2'b01) &&
                    (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[6:0] == 7'b0110011) &&
                    (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[14:12] == 3'b001);

endmodule
```

Здесь мы проверяем загружаемую инструкцию на наличие операционного кода, соответсвующего команде `sll`. При нахождении мы выводим сообщение о том, что обнаружили инструкцию и рядом мы выводим значение регистра PC. 

Затем мы перекомпилируем проект и попробуем его запустить. После запуска мы получаем следующий вывод:

```
---Test:                          sll.hex
Detect Left Shift | PC = 000002a0
Detect Left Shift | PC = 000002ac
Detect Left Shift | PC = 000002bc
Detect Left Shift | PC = 00000342
Detect Left Shift | PC = 0000035a
Detect Left Shift | PC = 00000376
Detect Left Shift | PC = 00000392
Detect Left Shift | PC = 000003ae
Detect Left Shift | PC = 000003c6
Detect Left Shift | PC = 000003fc
Detect Left Shift | PC = 00000438
Detect Left Shift | PC = 0000045c
Detect Left Shift | PC = 0000047e
Detect Left Shift | PC = 00000480
Detect Left Shift | PC = 000004ba
Detect Left Shift | PC = 000004bc
Detect Left Shift | PC = 000004fa
Detect Left Shift | PC = 000004fa
Detect Left Shift | PC = 00000536
Detect Left Shift | PC = 00000536
Detect Left Shift | PC = 00000556
Detect Left Shift | PC = 00000556
Detect Left Shift | PC = 00000576
Detect Left Shift | PC = 00000576
Detect Left Shift | PC = 00000616
Detect Left Shift | PC = 00000616
Detect Left Shift | PC = 00000636
Detect Left Shift | PC = 00000636
Detect Left Shift | PC = 00000660
Detect Left Shift | PC = 00000670
Test passed

#--------------------------------------
# Summary: 1/1 tests passed
#--------------------------------------
```

Из сообщения можно сделать вывод, что написанный блок корректно находит команду `sll` и выводит значение регистра PC.
