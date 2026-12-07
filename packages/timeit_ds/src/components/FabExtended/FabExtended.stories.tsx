import type { Meta, StoryObj } from '@storybook/react-vite';
import { FabExtended } from './FabExtended';

const meta = {
  title: 'Components/FabExtended',
  component: FabExtended,
  tags: ['autodocs'],
} satisfies Meta<typeof FabExtended>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
